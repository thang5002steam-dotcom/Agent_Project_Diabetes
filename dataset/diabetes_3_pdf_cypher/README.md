# 3 PDF → Knowledge Graph (Neo4j 5 / AuraDB)

Chạy mỗi file Cypher như một statement độc lập. Có thể chạy sau 9 file Vinmec hoặc riêng. Cùng nhãn DiabetesConcept, DiabetesSource, MENTIONS; cùng ID với concept cũ. ON CREATE SET giữ thuộc tính node hiện hữu. Quan hệ giữ riêng theo source_id; MERGE cho phép chạy lại tuần tự.

Các quan hệ dùng section, page (nếu xác định được), requires_review và thuộc tính định lượng khi cần. PDF Bộ Y tế dùng trang in; NDSS dùng trang PDF 1–4. Các ngưỡng chẩn đoán và mục tiêu điều trị không được dùng thay nhau.

Bản Bộ Y tế là Quyết định 5481/QĐ-BYT (2020); có sửa đổi 1353/QĐ-BYT (2021) chưa được nhập. NDSS là hướng dẫn Úc 2023, không phải phác đồ Việt Nam. Đây là tập fact chọn lọc, không phải trích xuất toàn văn; không nhập liều thuốc, điều chỉnh insulin, quy trình cấp cứu chi tiết, số liệu dịch tễ hay chính sách trợ giá tại Úc. Không dùng để tự chẩn đoán/kê đơn. Mọi thông số và hướng dẫn lâm sàng phải được thẩm định. Chưa chạy trên Neo4j thực tế.

Thống kê theo nguồn (concept có thể dùng chung giữa các file):
- 10_moh_diabetes_type2_guideline.cypher: 71 concept, 74 quan hệ tri thức, 71 MENTIONS.
- 11_ndss_diabetes_complications.cypher: 57 concept, 58 quan hệ tri thức, 57 MENTIONS.
- 12_ndss_blood_glucose_monitoring.cypher: 37 concept, 42 quan hệ tri thức, 37 MENTIONS.

Kiểm tra:
```cypher
MATCH (s:DiabetesSource) WHERE s.source_type = 'pdf'
OPTIONAL MATCH (s)-[:MENTIONS]->(n:DiabetesConcept)
WITH s, count(DISTINCT n) AS concepts
OPTIONAL MATCH (:DiabetesConcept)-[r]->(:DiabetesConcept) WHERE r.source_id = s.id
RETURN s.id AS source, concepts, count(r) AS facts;
```
