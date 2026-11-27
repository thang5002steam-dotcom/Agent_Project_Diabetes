// Neo4j 5.x / AuraDB: run as one Cypher statement.
// Source: https://www.vinmec.com/vie/bai-viet/cac-loai-trai-cay-lanh-manh-cho-benh-nhan-tieu-duong-vi
// Source-derived factual graph; not diagnostic or prescribing guidance.
// requires_review=true: verify before clinical use. Existing node metadata is preserved.
MERGE (source:DiabetesSource {id: "vinmec_diabetes_fruits"})
SET source += {id: "vinmec_diabetes_fruits", title: "Các loại trái cây lành mạnh cho bệnh nhân tiểu đường", url: "https://www.vinmec.com/vie/bai-viet/cac-loai-trai-cay-lanh-manh-cho-benh-nhan-tieu-duong-vi", publisher: "Vinmec", language: "vi", reference: "WebMD", updated_date: "2024-07-22"}
WITH source
CALL {
  WITH source
  UNWIND [
    {id: "apple", name: "Táo", category: "food"},
    {id: "banana", name: "Chuối", category: "food"},
    {id: "blackberry", name: "Dâu đen", category: "food"},
    {id: "carbohydrate", name: "Carbohydrate", category: "nutrition"},
    {id: "check_food_label", name: "Đọc nhãn thực phẩm", category: "management"},
    {id: "diet", name: "Ăn uống lành mạnh", category: "management"},
    {id: "dried_fruit", name: "Trái cây khô", category: "nutrition"},
    {id: "fiber", name: "Chất xơ", category: "nutrition"},
    {id: "fresh_frozen_fruit", name: "Trái cây tươi hoặc đông lạnh", category: "nutrition"},
    {id: "fruit", name: "Trái cây", category: "nutrition"},
    {id: "fruit_juice", name: "Nước ép trái cây", category: "nutrition"},
    {id: "glycemic_index", name: "Chỉ số đường huyết (GI)", category: "nutrition"},
    {id: "glycemic_load", name: "Tải lượng đường huyết (GL)", category: "nutrition"},
    {id: "high_gi_food", name: "Thực phẩm GI cao", category: "nutrition"},
    {id: "limit_added_sugar", name: "Hạn chế đường thêm", category: "management"},
    {id: "low_gi_food", name: "Thực phẩm GI thấp", category: "nutrition"},
    {id: "mango", name: "Xoài", category: "food"},
    {id: "orange", name: "Cam", category: "food"},
    {id: "pear", name: "Lê", category: "food"},
    {id: "phytochemicals", name: "Hoạt chất thực vật", category: "nutrition"},
    {id: "pineapple", name: "Dứa", category: "food"},
    {id: "portion_control", name: "Kiểm soát khẩu phần", category: "management"},
    {id: "spread_fruit", name: "Chia khẩu phần trái cây trong ngày", category: "management"},
    {id: "strawberry", name: "Dâu tây", category: "food"},
    {id: "tomato", name: "Cà chua", category: "food"},
    {id: "type2", name: "Tiểu đường type 2", category: "disease"},
    {id: "watermelon", name: "Dưa hấu", category: "food"},
    {id: "whole_fruit", name: "Trái cây nguyên quả", category: "nutrition"}
  ] AS row
  MERGE (n:DiabetesConcept {id: row.id})
  ON CREATE SET n += row
  MERGE (source)-[:MENTIONS]->(n)
  RETURN count(*) AS concept_count
}
CALL {
  WITH source
  UNWIND [
    {a: "glycemic_load", b: "glycemic_index", section: "gi_gl"},
    {a: "glycemic_load", b: "portion_control", section: "gi_gl"},
    {a: "fruit_juice", b: "type2", section: "eating", context: "reported association with high intake, not causation"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:ASSOCIATED_WITH {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_1
}
CALL {
  WITH source
  UNWIND [
    {a: "fruit", b: "fiber", section: "nutrition"},
    {a: "fruit", b: "carbohydrate", section: "nutrition"},
    {a: "fruit", b: "phytochemicals", section: "nutrition"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:CONTAINS_NUTRIENT {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_2
}
CALL {
  WITH source
  UNWIND [
    {a: "diet", b: "fruit", section: "nutrition"},
    {a: "fruit", b: "fresh_frozen_fruit", section: "eating"},
    {a: "fruit", b: "whole_fruit", section: "eating"},
    {a: "fruit", b: "dried_fruit", section: "eating"},
    {a: "fruit", b: "fruit_juice", section: "eating"},
    {a: "fruit", b: "blackberry", section: "examples"},
    {a: "fruit", b: "strawberry", section: "examples"},
    {a: "fruit", b: "tomato", section: "examples"},
    {a: "fruit", b: "orange", section: "examples"},
    {a: "fruit", b: "apple", section: "examples"},
    {a: "fruit", b: "banana", section: "examples"},
    {a: "fruit", b: "mango", section: "examples"},
    {a: "fruit", b: "pear", section: "examples"},
    {a: "fruit", b: "pineapple", section: "examples"},
    {a: "fruit", b: "watermelon", section: "examples"},
    {a: "low_gi_food", b: "apple", section: "gi"},
    {a: "low_gi_food", b: "orange", section: "gi"},
    {a: "low_gi_food", b: "banana", section: "gi"},
    {a: "low_gi_food", b: "mango", section: "gi"},
    {a: "low_gi_food", b: "pear", section: "gi"},
    {a: "high_gi_food", b: "pineapple", section: "gi"},
    {a: "high_gi_food", b: "watermelon", section: "gi"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:HAS_MEMBER {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_3
}
CALL {
  WITH source
  UNWIND [
    {a: "orange", b: "glycemic_index", section: "gi_gl", value: 52}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:HAS_REPORTED_GI {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_4
}
CALL {
  WITH source
  UNWIND [
    {a: "orange", b: "glycemic_load", section: "gi_gl", value: 4.4, portion: "one orange"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:HAS_REPORTED_GL {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_5
}
CALL {
  WITH source
  UNWIND [
    {a: "blackberry", b: "carbohydrate", section: "examples", portion: "one cup", kcal: 62, carbohydrate_g: 14, fiber_g: 7.6},
    {a: "strawberry", b: "carbohydrate", section: "examples", portion: "one cup whole", kcal: 46, carbohydrate_g: 11, fiber_g: 3},
    {a: "tomato", b: "carbohydrate", section: "examples", portion: "one cup sliced or chopped", kcal: 32, carbohydrate_g: 7, fiber_g: 2},
    {a: "orange", b: "carbohydrate", section: "examples", portion: "one medium fruit", kcal: 69, carbohydrate_g: 17, fiber_g: 3}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:HAS_REPORTED_NUTRITION {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_6
}
CALL {
  WITH source
  UNWIND [
    {a: "diet", b: "fruit_juice", section: "eating", context: "portion and carbohydrate consideration"},
    {a: "diet", b: "dried_fruit", section: "eating", context: "portion and carbohydrate consideration"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:LIMITS_FOOD {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_7
}
CALL {
  WITH source
  UNWIND [
    {a: "fruit", b: "portion_control", section: "eating"},
    {a: "fruit", b: "spread_fruit", section: "eating"},
    {a: "fruit", b: "check_food_label", section: "eating"},
    {a: "fruit", b: "limit_added_sugar", section: "eating"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MANAGED_BY {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_8
}
CALL {
  WITH source
  UNWIND [
    {a: "diet", b: "fresh_frozen_fruit", section: "eating"},
    {a: "diet", b: "whole_fruit", section: "eating"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:PREFERS_FOOD {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_9
}
RETURN source.id AS source_id, concept_count,
       rel_count_1 + rel_count_2 + rel_count_3 + rel_count_4 + rel_count_5 + rel_count_6 + rel_count_7 + rel_count_8 + rel_count_9 AS fact_count;
