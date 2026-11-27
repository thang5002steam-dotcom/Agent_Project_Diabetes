# Danh sách Đường dẫn Truy cập Hệ thống & Nguồn Dữ liệu Dự án (DiaCare AI)

Tài liệu này tổng hợp toàn bộ các đường dẫn (URLs) mà bạn sử dụng trong quá trình vận hành, quản trị hệ thống cũng như toàn bộ 12 đường dẫn bài viết/tài liệu y khoa gốc đã được trích xuất vào Đồ thị Tri thức Neo4j.

---

## 1. Đường dẫn Truy cập Hệ thống & Quản trị (System & Admin Links)

| STT | Hạng mục | Đường dẫn (URL) | Ghi chú sử dụng |
| :-: | :--- | :--- | :--- |
| 1 | **Giao diện Web DiaCare AI** | http://127.0.0.1:8080 | Giao diện chính (Khởi động bằng file `start_diacare_web.bat`) |
| 2 | **Tài liệu API (Swagger UI)** | http://127.0.0.1:8080/docs | Giao diện kiểm thử nhanh các REST API (`/api/chat`, `/api/predict`, `/api/status`) |
| 3 | **Kiểm tra Trạng thái Hệ thống** | http://127.0.0.1:8080/api/status | Xem nhanh kết nối Neo4j, RL Router và ML Classifier dạng JSON |
| 4 | **GitHub Repository Dự án** | https://github.com/thang5002steam-dotcom/Agent_Project_Diabetes.git | Kho lưu trữ mã nguồn chính thức của đồ án |
| 5 | **Neo4j Aura Console** | https://console.neo4j.io | Trang quản lý Cloud Instance Neo4j (`3090a79a`) |
| 6 | **Neo4j Workspace (Xem Graph)** | https://workspace-preview.neo4j.io/workspace/query | Công cụ chạy lệnh Cypher và vẽ sơ đồ mạng lưới Node – Cạnh |
| 7 | **Neo4j Bolt/Aura URI** | `neo4j+s://3090a79a.databases.neo4j.io` | Địa chỉ kết nối Driver trong file `.env` (User: `neo4j`) |
| 8 | **Google AI Studio (API Key)** | https://aistudio.google.com/apikey | Trang quản lý `GOOGLE_API_KEY` cho mô hình Gemini Sub-Agents |

---

## 2. Danh sách 9 Đường dẫn Bài viết Y khoa Vinmec (Đồ thị Tri thức `01` – `09`)

Các đường dẫn bài viết gốc từ **Hệ thống Y tế Vinmec** được trích xuất thành các Node `:DiabetesConcept` và `:DiabetesSource` trong thư mục `dataset/`:

| File Cypher trong `dataset/` | Mã Nguồn (`source.id`) | Tiêu đề Bài viết Y khoa | Đường dẫn Truy cập Gốc (URL) |
| :--- | :--- | :--- | :--- |
| `kg_01_diabetes_types_p1.cypher` | `vinmec_diabetes_types_part_1` | Các loại bệnh tiểu đường (Phần 1) | https://www.vinmec.com/vie/bai-viet/cac-loai-benh-tieu-duong-phan-1 |
| `kg_02_diabetes_types_p2.cypher` | `vinmec_diabetes_types_part_2` | Các loại bệnh tiểu đường (Phần 2) | https://www.vinmec.com/vie/bai-viet/cac-loai-benh-tieu-duong-phan-2 |
| `kg_03_early_symptoms.cypher` | `vinmec_diabetes_symptoms` | Dấu hiệu sớm báo hiệu bệnh tiểu đường | https://www.vinmec.com/vie/bai-viet/dau-hieu-som-bao-hieu-benh-tieu-duong-vi |
| `kg_04_common_medications.cypher` | `vinmec_diabetes_medications` | Các loại thuốc trị tiểu đường phổ biến | https://www.vinmec.com/vie/bai-viet/cac-loai-thuoc-tri-tieu-duong-pho-bien-vi |
| `kg_05_disease_overview.cypher` | `vinmec_diabetes_overview` | Tổng quan về bệnh đái tháo đường | https://www.vinmec.com/vie/bai-viet/tong-quan-ve-benh-dai-thao-duong-vi |
| `kg_06_recommended_vegetables.cypher` | `vinmec_diabetes_vegetables` | Các loại rau người bệnh tiểu đường nên ăn | https://www.vinmec.com/vie/bai-viet/cac-loai-rau-nguoi-benh-tieu-duong-nen-vi |
| `kg_07_herbs_supplements.cypher` | `vinmec_diabetes_supplements` | Các loại thảo mộc và bổ sung cho bệnh tiểu đường | https://www.vinmec.com/vie/bai-viet/cac-loai-thao-moc-va-bo-sung-cho-benh-tieu-duong-vi |
| `kg_08_healthy_fruits.cypher` | `vinmec_diabetes_fruits` | Các loại trái cây lành mạnh cho bệnh nhân tiểu đường | https://www.vinmec.com/vie/bai-viet/cac-loai-trai-cay-lanh-manh-cho-benh-nhan-tieu-duong-vi |
| `kg_09_annual_vaccines.cypher` | `vinmec_diabetes_vaccines` | Bệnh nhân tiểu đường nên được tiêm các loại vắc xin này hàng năm | https://www.vinmec.com/vie/bai-viet/benh-nhan-tieu-duong-nen-duoc-tiem-cac-loai-vac-xin-nay-hang-nam-vi |

---

## 3. Danh sách 3 Đường dẫn Tài liệu Phác đồ & Hướng dẫn PDF (`10` – `12`)

Các tài liệu PDF chuyên môn từ **Bộ Y tế Việt Nam** và **NDSS (Australia)** được chuẩn hóa vào đồ thị tri thức:

| File Cypher trong `dataset/` | Cơ quan Ban hành & Mã hiệu | Tiêu đề Tài liệu PDF | Đường dẫn Truy cập Gốc (URL) |
| :--- | :--- | :--- | :--- |
| `kg_10_moh_type2_protocol.cypher` | Bộ Y tế Việt Nam (`5481/QĐ-BYT`) | Hướng dẫn chẩn đoán và điều trị đái tháo đường típ 2 | https://daithaoduong.com/wp-content/uploads/Phac-do-Bo-Y-Te-dieu-tri-dai-thao-duong-type-2.pdf |
| `kg_11_ndss_complications.cypher` | NDSS Australia (`NDSSFS015V`) | Các biến chứng liên quan đến bệnh tiểu đường | https://www.ndss.com.au/wp-content/uploads/fact-sheets/translated/fact-sheet-diabetes-related-complications-vietnamese.pdf |
| `kg_12_ndss_glucose_monitoring.cypher` | NDSS Australia (`NDSSFS004V`) | Theo dõi đường huyết | https://www.ndss.com.au/wp-content/uploads/fact-sheets/translated/fact-sheet-blood-glucose-monitoring-vietnamese.pdf |

---

## 4. Câu lệnh Cypher để Truy xuất Danh sách Link Trực tiếp từ Neo4j

Nếu bạn đang mở **Neo4j Workspace** và muốn hiển thị bảng toàn bộ các đường dẫn nguồn đang lưu trong Database, hãy chạy lệnh:

```cypher
MATCH (s:DiabetesSource)
RETURN s.id AS Ma_Nguon,
       s.publisher AS Don_Vi,
       s.title AS Tieu_De,
       s.url AS Link_Truy_Cap
ORDER BY s.id
```

