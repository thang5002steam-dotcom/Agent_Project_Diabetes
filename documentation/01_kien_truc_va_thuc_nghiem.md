# 2. Phụ lục dữ liệu và thực nghiệm

## 2.1. Danh mục nguồn chi tiết, schema dữ liệu, Cypher mẫu, cấu hình huấn luyện, kịch bản kiểm thử và kết quả bổ sung

### 2.1.1. Danh mục nguồn dữ liệu và thành phần hệ thống

| Thành phần | Đường dẫn trong dự án | Vai trò |
| :--- | :--- | :--- |
| Root Agent (RL Router) | `medical_core/q_router_engine.py`, `medical_core/multi_agent_hub.py` | Điều phối câu hỏi người dùng tới các chuyên gia con bằng mô hình RL |
| Ánh xạ hành động | `medical_core/routing_actions.py` | Định nghĩa `RouterAction` (9 hành động) và `ACTION_AGENT_MAP` |
| Mô hình RL Router (Text) | `rl_routing_lab/router_artifacts/q_router_text_model.joblib` | Mô hình `TfidfVectorizer` + `Ridge` Q-model nhận đầu vào text thuần |
| Mô hình RL Router (Q-table) | `rl_routing_lab/router_artifacts/q_router_table_model.joblib` | Bảng `q_table` 5-bit `(2×2×2×2×2×9)` từ quá trình huấn luyện Q-learning |
| Notebook huấn luyện Router | `rl_routing_lab/train_q_learning_router.ipynb` | Huấn luyện và đánh giá Rule-based, Q-learning 5-bit và Text RL Router |
| Bảng kết quả đối chuẩn | `rl_routing_lab/router_artifacts/router_benchmark.csv` | So sánh hiệu năng giữa Rule-based và RL Router trên tập test |
| Mô hình phân loại tiểu đường | `risk_classification_lab/risk_classifier_model.joblib` | Pipeline `ColumnTransformer` (`StandardScaler`, `OneHotEncoder`) + `LogisticRegression` |
| Chuyên gia dự đoán bệnh | `medical_core/risk_predictor/ml_predictor.py` | Hàm `classify_diabetes` (hỗ trợ thiếu chỉ số bằng `mean_` từ `StandardScaler`) |
| Chuyên gia tư vấn thuốc | `medical_core/pharmacy_advisor/drug_queries.py` | Truy vấn đồ thị tri thức thuốc–bệnh trên Neo4j Aura |
| Chuyên gia kiến thức bệnh học | `medical_core/clinical_knowledge/knowledge_queries.py` | Truy vấn đồ thị tri thức Vinmec về tiểu đường trên Neo4j Aura |
| Kết nối Neo4j | `medical_core/graph_db/neo4j_client.py` | Quản lý driver và thực thi truy vấn Cypher tới Neo4j Aura |

---

### 2.1.2. Schema dữ liệu

#### a) Schema không gian hành động của RL Router (`medical_core/routing_actions.py`)

| Mã (`RouterAction`) | Tên hành động | Danh sách Sub-agent thực thi (`ACTION_AGENT_MAP`) |
| :---: | :--- | :--- |
| `0` | `NO_TOOL` | `[]` (Trả lời trực tiếp) |
| `1` | `SEARCH_DISEASE` | `["diabetes_information_agent"]` |
| `2` | `LOOKUP_MEDICATION` | `["drug_recommendation_agent"]` |
| `3` | `PREDICT` | `["diabetes_classifier_agent"]` |
| `4` | `PREDICT_SEARCH` | `["diabetes_classifier_agent", "diabetes_information_agent"]` |
| `5` | `PREDICT_MEDICATION` | `["diabetes_classifier_agent", "drug_recommendation_agent"]` |
| `6` | `SEARCH_MEDICATION` | `["diabetes_information_agent", "drug_recommendation_agent"]` |
| `7` | `ALL` | `["diabetes_classifier_agent", "diabetes_information_agent", "drug_recommendation_agent"]` |
| `8` | `ASK_CLARIFY` | `[]` (Yêu cầu bổ sung thông tin) |

#### b) Schema đầu vào mô hình phân loại tiểu đường (`medical_core/risk_predictor/ml_predictor.py`)

| Trường dữ liệu | Kiểu | Mô tả & giá trị hợp lệ | Giá trị mặc định khi thiếu |
| :--- | :--- | :--- | :--- |
| `gender` | `str` | Giới tính (`Male`, `Female`, `Other`) | `"Other"` |
| `age` | `float` | Độ tuổi (năm) | `mean_` từ `StandardScaler` |
| `hypertension` | `int` | Tiền sử tăng huyết áp (`0`: Không, `1`: Có) | `0` |
| `heart_disease` | `int` | Tiền sử bệnh tim (`0`: Không, `1`: Có) | `0` |
| `smoking_history` | `str` | Tiền sử hút thuốc (`never`, `current`, `former`, `ever`, `not current`, `No Info`) | `"No Info"` |
| `bmi` | `float` | Chỉ số khối cơ thể (BMI) | `mean_` từ `StandardScaler` |
| `HbA1c_level` | `float` | Chỉ số HbA1c | `mean_` từ `StandardScaler` |
| `blood_glucose_level` | `float` | Mức đường huyết lúc đo | `mean_` từ `StandardScaler` |

#### c) Schema đồ thị tri thức Neo4j

- **Đồ thị Thuốc – Bệnh (`drug_recommendation`):**
  - Node `:Disease` (`y_id`, `y_name`, `y_source`)
  - Node `:Drug` (`x_id`, `x_name`, `x_source`)
  - Quan hệ `(:Disease)-[:INDICATION {relation}]->(:Drug)`
- **Đồ thị Kiến thức Tiểu đường Vinmec (`diabetes_information`):**
  - Node `:DiabetesConcept` (`id`, `name`, `category`)
  - Các quan hệ: `:MAY_HAVE_SYMPTOM`, `:HAS_WARNING_SIGN`, `:MAY_HAVE_COMPLICATION`

---

### 2.1.3. Câu truy vấn Cypher mẫu

**1. Tìm thuốc điều trị theo tên bệnh (`medical_core/pharmacy_advisor/drug_queries.py`):**

```cypher
MATCH (b:Disease)-[r:INDICATION]->(d:Drug)
WHERE toLower(b.y_name) CONTAINS toLower($disease_name)
RETURN DISTINCT d.x_id AS id,
                d.x_name AS name,
                d.x_source AS source,
                r.relation AS relation
ORDER BY name
```

**2. Truy xuất triệu chứng, dấu hiệu cảnh báo và biến chứng (`medical_core/clinical_knowledge/knowledge_queries.py`):**

```cypher
MATCH (d:DiabetesConcept)
WHERE toLower(d.name) CONTAINS toLower($condition_name)
   OR toLower(d.id) CONTAINS toLower($condition_name)
MATCH (d)-[r:MAY_HAVE_SYMPTOM|HAS_WARNING_SIGN|MAY_HAVE_COMPLICATION]->(s:DiabetesConcept)
RETURN DISTINCT d.name AS condition,
                type(r) AS relation_type,
                s.name AS symptom_or_complication,
                s.category AS category,
                r.section AS section
ORDER BY relation_type, symptom_or_complication
```

---

### 2.1.4. Cấu hình huấn luyện và vận hành

- **Text RL Router (`q_router_text_model.joblib`):**
  - Bộ trích xuất đặc trưng: `TfidfVectorizer(ngram_range=(1, 2), max_features=5000)` trên văn bản ghép `question + " " + context`.
  - Mô hình Q-value: `Ridge(alpha=1.0)` học trực tiếp ma trận phần thưởng `R["train"]` cho 9 hành động.
- **Mô hình phân loại tiểu đường (`risk_classifier_model.joblib`):**
  - `ColumnTransformer`: `StandardScaler()` cho 4 biến số (`age`, `bmi`, `HbA1c_level`, `blood_glucose_level`), `OneHotEncoder(handle_unknown='ignore')` cho 2 biến phân loại (`gender`, `smoking_history`), `remainder='passthrough'` cho `hypertension` và `heart_disease`.
  - Bộ phân loại: `LogisticRegression(C=0.1, max_iter=1000, random_state=42)`.
- **Cấu hình LLM cho Sub-agents (`.env` và `medical_core/multi_agent_hub.py`):**
  - Biến môi trường: `SUB_AGENT_MODEL=gemini-3.1-flash-lite`
  - Cơ chế retry: `HttpRetryOptions(attempts=5, initial_delay=3.0, max_delay=30.0, http_status_codes=[429, 503])`

---

### 2.1.5. Kịch bản kiểm thử và kết quả bổ sung

#### a) Kiểm thử định tuyến của `RLRootAgent` (`q_router_text_model.joblib`)

| Câu hỏi kiểm thử | Hành động dự đoán | Chế độ (`mode`) | Sub-agent được gọi |
| :--- | :--- | :--- | :--- |
| `"Xin chào"` | `NO_TOOL` | `direct` | `[]` |
| `"Bệnh tiểu đường có triệu chứng gì?"` | `SEARCH_DISEASE` | `execute` | `diabetes_information_agent` |
| `"Thuốc metformin dùng trị bệnh gì?"` | `LOOKUP_MEDICATION` | `execute` | `drug_recommendation_agent` |
| `"Tôi muốn biết thông tin thuốc metformin và biến chứng tiểu đường"` | `SEARCH_MEDICATION` | `execute` | `diabetes_information_agent`, `drug_recommendation_agent` |
| `"Dự đoán nguy cơ mắc tiểu đường cho tôi, BMI: 28"` | `ASK_CLARIFY` | `clarify` | `[]` |

#### b) Kiểm thử dự đoán thiếu chỉ số (`classify_diabetes`)

- Đầu vào: `classify_diabetes(bmi=28.0, HbA1c_level=6.8)` (thiếu 6 chỉ số còn lại, tự động điền `mean_` từ `StandardScaler` và giá trị mặc định).
- Kết quả: `has_diabetes=False`, `prediction_label="Không mắc tiểu đường (Negative)"`, `confidence_percentage="94.19%"`.

#### c) Bảng đối chuẩn hiệu năng định tuyến (`rl_routing_lab/router_artifacts/router_benchmark.csv`)

| Phương pháp | Exact action | Exact tool set | Micro F1 | Macro F1 | Mean reward | Routing latency (ms) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| Rule-based | 0.7683 | 0.7839 | 0.9083 | 0.9007 | 3.2972 | 0.1203 |
| RL Router | 0.7683 | 0.7839 | 0.9083 | 0.9007 | 3.2972 | 0.1074 |
