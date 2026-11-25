# Vinmec Diabetes Knowledge Graph — 9 nguồn

- Chạy từng file .cypher riêng, theo thứ tự 01–09 trong Neo4j Aura Query. File 01 là bản gốc không sửa; có thể bỏ qua nếu đã import.
- Mỗi file là một câu lệnh Cypher, MERGE theo id và source_id; không DELETE. Không chạy song song.
- Khuyến nghị chạy từng constraint riêng trước khi import (nếu đã có ID trùng thì cần xử lý trước):

```cypher
CREATE CONSTRAINT diabetes_concept_id IF NOT EXISTS FOR (n:DiabetesConcept) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT diabetes_source_id IF NOT EXISTS FOR (s:DiabetesSource) REQUIRE s.id IS UNIQUE;
```

- Các node `DiabetesConcept` và `DiabetesSource` độc lập với `Drug`, `Disease` của đồ thị thuốc. Quan hệ giữa concept mang `source_id`, `section` và các thuộc tính theo từng nguồn.
- File 02–09 thêm một số loại quan hệ mới để mô tả dinh dưỡng, dược lý, tiêm chủng, v.v.
- Các số liệu là nội dung nguồn, không phải hướng dẫn hiện hành đã xác minh. Bỏ các phác đồ/liều thuốc, liều thảo dược, lịch tiêm chi tiết và thống kê không cần thiết. Các cạnh `requires_review=true` và node cùng cờ phải được lọc hoặc kiểm chứng; kể cả cạnh không có cờ cũng không phải hướng dẫn lâm sàng. Không dùng đồ thị để chẩn đoán hay kê đơn.
- Chỉ kiểm tra tĩnh dữ liệu, chưa chạy trên Neo4j thật. Dữ liệu nguồn có thể khác nhau hoặc lỗi thời; ví dụ khoảng glucose tiền tiểu đường ở phần 1 khác ngưỡng FPG ở bài tổng quan. Không hợp nhất hai giá trị.

## Kiểm tra
```cypher
MATCH (s:DiabetesSource)-[:MENTIONS]->(n:DiabetesConcept)
RETURN s.id AS source, count(DISTINCT n) AS concepts ORDER BY source;
```
```cypher
MATCH (a:DiabetesConcept)-[r]->(b:DiabetesConcept)
MATCH (s:DiabetesSource {id:r.source_id})
RETURN a.name, type(r), b.name, r.section, r.requires_review, s.url LIMIT 100;
```

## Thống kê dự kiến (database trống với namespace này)
| File | Concepts được nhắc | Quan hệ tri thức | Concept mới theo thứ tự |
|---|---:|---:|---:|
| 01 (gốc) | 65 | 76 | 65 |
| 02_vinmec_diabetes_types_part_2.cypher | 54 | 64 | 34 |
| 03_vinmec_diabetes_symptoms.cypher | 33 | 39 | 8 |
| 04_vinmec_diabetes_medications.cypher | 89 | 91 | 68 |
| 05_vinmec_diabetes_overview.cypher | 51 | 58 | 19 |
| 06_vinmec_diabetes_vegetables.cypher | 48 | 57 | 44 |
| 07_vinmec_diabetes_supplements.cypher | 31 | 39 | 16 |
| 08_vinmec_diabetes_fruits.cypher | 28 | 42 | 18 |
| 09_vinmec_diabetes_vaccines.cypher | 26 | 32 | 23 |

Tổng concept riêng biệt: 295; nguồn: 9; quan hệ tri thức: 498; MENTIONS: 425.
