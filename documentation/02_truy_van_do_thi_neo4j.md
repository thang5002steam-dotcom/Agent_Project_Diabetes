# Hướng dẫn Xem Đồ thị Tri thức (Knowledge Graph) trên Neo4j Aura

Tài liệu này lưu trữ các đường dẫn truy cập và bộ câu lệnh **Cypher** mẫu để vẽ sơ đồ mạng lưới (Nodes & Relationships) trực quan trên **Neo4j Browser / Neo4j Workspace** phục vụ kiểm tra dữ liệu và demo đồ án.

---

## 1. Thông tin Truy cập Neo4j Aura

1. **Đường dẫn mở trình xem đồ thị**:
   - **Neo4j Aura Console**: https://console.neo4j.io
   - **Neo4j Workspace (Truy vấn trực tiếp)**: https://workspace-preview.neo4j.io/workspace/query
2. **Thông tin đăng nhập Instance**:
   - **Connection URI**: `neo4j+s://3090a79a.databases.neo4j.io`
   - **Database**: `neo4j`
   - **Username**: `neo4j`
   - **Password**: *(Xem biến `NEO4J_PASSWORD` trong file `.env` ở thư mục gốc dự án)*

> **Mẹo hiển thị tên tiếng Việt trên hình tròn (Node)**:
> Sau khi chạy lệnh Cypher, ở cột bên phải màn hình Neo4j:
> - Bấm vào nhãn **`DiabetesConcept`** $\rightarrow$ Ở mục **Caption** phía dưới cùng, chọn **`name`**.
> - Bấm vào nhãn **`Drug`** $\rightarrow$ Chọn Caption là **`x_name`**.
> - Bấm vào nhãn **`Disease`** $\rightarrow$ Chọn Caption là **`y_name`**.

---

## 2. Các Câu lệnh Cypher Vẽ Đồ thị Trực quan (Graph View)

> **Lưu ý**: Để Neo4j vẽ ra hình mạng lưới các đỉnh và mũi tên, câu lệnh `RETURN` phải trả về các biến đỉnh và cạnh (ví dụ `RETURN a, r, b`), không chấm thuộc tính (`.name`).

### 2.1. Xem tổng quan toàn bộ Đồ thị Tri thức (Cả Bệnh học & Thuốc)
```cypher
MATCH (n)-[r]->(m)
RETURN n, r, m
LIMIT 100
```

### 2.2. Xem Đồ thị Thuốc – Chỉ định Điều trị Bệnh (`Drug Recommendation Agent`)
Hiển thị các nhóm bệnh (`:Disease`) và các hoạt chất thuốc (`:Drug`) nối với nhau qua quan hệ chỉ định `:INDICATION`:
```cypher
MATCH (b:Disease)-[r:INDICATION]->(d:Drug)
RETURN b, r, d
LIMIT 80
```

Tìm riêng các thuốc điều trị **Tiểu đường (Diabetes)** dưới dạng sơ đồ:
```cypher
MATCH (b:Disease)-[r:INDICATION]->(d:Drug)
WHERE toLower(b.y_name) CONTAINS 'diabetes'
RETURN b, r, d
```

### 2.3. Xem Đồ thị Kiến thức Tiểu đường Vinmec (`Diabetes Information Agent`)
Hiển thị mạng lưới các khái niệm y khoa (`:DiabetesConcept`):
```cypher
MATCH (a:DiabetesConcept)-[r]->(b:DiabetesConcept)
RETURN a, r, b
LIMIT 80
```

### 2.4. Xem riêng Sơ đồ Triệu chứng, Dấu hiệu Cảnh báo & Biến chứng
```cypher
MATCH (d:DiabetesConcept)-[r:MAY_HAVE_SYMPTOM|HAS_WARNING_SIGN|MAY_HAVE_COMPLICATION]->(s:DiabetesConcept)
RETURN d, r, s
LIMIT 70
```

### 2.5. Xem riêng Sơ đồ Dinh dưỡng (Thực phẩm Nên ăn, Cần hạn chế & Lối sống)
```cypher
MATCH (d:DiabetesConcept)-[r:PREFERS_FOOD|LIMITS_FOOD|MANAGED_BY|CONTAINS_NUTRIENT]->(f:DiabetesConcept)
RETURN d, r, f
LIMIT 70
```

### 2.6. Xem riêng Sơ đồ Các Thể bệnh Tiểu đường & Quy luật Tiến triển
(Type 1, Type 2, Tiền tiểu đường, Tiểu đường thai kỳ, LADA, MODY...):
```cypher
MATCH (d:DiabetesConcept)-[r:HAS_SUBTYPE|MAY_PROGRESS_TO]->(s:DiabetesConcept)
RETURN d, r, s
```

### 2.7. Xem riêng Sơ đồ Thực phẩm Bổ sung (Thảo mộc) & Vắc-xin Khuyến cáo
```cypher
MATCH (d:DiabetesConcept)-[r:SUPPLEMENT_MENTIONED|VACCINE_MENTIONED|TARGETS_DISEASE]->(item:DiabetesConcept)
RETURN d, r, item
```

---

## 3. Các Câu lệnh Cypher Thống kê & Kiểm tra Dữ liệu (Table View)

### 3.1. Đếm số lượng Node theo từng Nhãn (Label)
```cypher
MATCH (n)
RETURN labels(n)[0] AS Loai_Node, count(n) AS So_Luong
ORDER BY So_Luong DESC
```

### 3.2. Đếm số lượng Quan hệ (Relationships) theo từng Loại
```cypher
MATCH ()-[r]->()
RETURN type(r) AS Loai_Quan_He, count(r) AS So_Luong
ORDER BY So_Luong DESC
```

### 3.3. Xem cấu trúc Schema tổng thể của Đồ thị
```cypher
CALL db.schema.visualization()
```
*(Lệnh `CALL db.schema.visualization()` cực kỳ hữu ích khi chụp ảnh báo cáo đồ án vì nó vẽ ra sơ đồ Meta-Graph tổng quát của toàn bộ Database!)*

