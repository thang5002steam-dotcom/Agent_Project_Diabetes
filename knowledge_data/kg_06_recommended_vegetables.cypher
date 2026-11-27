// Neo4j 5.x / AuraDB: run as one Cypher statement.
// Source: https://www.vinmec.com/vie/bai-viet/cac-loai-rau-nguoi-benh-tieu-duong-nen-vi
// Source-derived factual graph; not diagnostic or prescribing guidance.
// requires_review=true: verify before clinical use. Existing node metadata is preserved.
MERGE (source:DiabetesSource {id: "vinmec_diabetes_vegetables"})
SET source += {id: "vinmec_diabetes_vegetables", title: "Các loại rau người bệnh tiểu đường nên ăn", url: "https://www.vinmec.com/vie/bai-viet/cac-loai-rau-nguoi-benh-tieu-duong-nen-vi", publisher: "Vinmec", language: "vi"}
WITH source
CALL {
  WITH source
  UNWIND [
    {id: "almonds", name: "Hạnh nhân", category: "food"},
    {id: "amaranth", name: "Rau dền", category: "food"},
    {id: "asparagus", name: "Măng tây", category: "food"},
    {id: "avocado", name: "Bơ", category: "food"},
    {id: "beetroot", name: "Củ cải đường", category: "food"},
    {id: "broccoli", name: "Bông cải xanh", category: "food"},
    {id: "brussels_sprouts", name: "Cải Brussels", category: "food"},
    {id: "cabbage", name: "Bắp cải", category: "food"},
    {id: "calorie_control", name: "Kiểm soát năng lượng", category: "management"},
    {id: "carbohydrate", name: "Carbohydrate", category: "nutrition"},
    {id: "carrot", name: "Cà rốt", category: "food"},
    {id: "cauliflower", name: "Súp lơ", category: "food"},
    {id: "celery", name: "Cần tây", category: "food"},
    {id: "constipation", name: "Táo bón", category: "condition"},
    {id: "diabetes", name: "Đái tháo đường", category: "disease"},
    {id: "diet", name: "Ăn uống lành mạnh", category: "management"},
    {id: "eggplant", name: "Cà tím", category: "food"},
    {id: "fiber", name: "Chất xơ", category: "nutrition"},
    {id: "glucose_monitoring", name: "Theo dõi đường huyết", category: "management"},
    {id: "glycemic_index", name: "Chỉ số đường huyết (GI)", category: "nutrition"},
    {id: "glycemic_load", name: "Tải lượng đường huyết (GL)", category: "nutrition"},
    {id: "green_beans", name: "Đậu xanh", category: "food"},
    {id: "high_gi_food", name: "Thực phẩm GI cao", category: "nutrition"},
    {id: "legumes", name: "Các loại đậu", category: "food"},
    {id: "lentils", name: "Đậu lăng", category: "food"},
    {id: "lettuce", name: "Rau diếp", category: "food"},
    {id: "limit_sodium", name: "Hạn chế natri", category: "management"},
    {id: "low_gi_food", name: "Thực phẩm GI thấp", category: "nutrition"},
    {id: "mustard_greens", name: "Rau cải mù tạt", category: "food"},
    {id: "nitrate", name: "Nitrat", category: "nutrition"},
    {id: "peas", name: "Đậu Hà Lan", category: "food"},
    {id: "pepper", name: "Ớt", category: "food"},
    {id: "plant_protein", name: "Protein thực vật", category: "nutrition"},
    {id: "portion_control", name: "Kiểm soát khẩu phần", category: "management"},
    {id: "potato", name: "Khoai tây", category: "food"},
    {id: "protein", name: "Protein", category: "nutrition"},
    {id: "pumpkin_seeds", name: "Hạt bí ngô", category: "food"},
    {id: "quinoa", name: "Quinoa", category: "food"},
    {id: "radish", name: "Củ cải", category: "food"},
    {id: "rhubarb", name: "Đại hoàng", category: "food"},
    {id: "snow_peas", name: "Đậu tuyết", category: "food"},
    {id: "soy_milk", name: "Sữa đậu nành", category: "food"},
    {id: "spinach", name: "Rau bina", category: "food"},
    {id: "tofu", name: "Đậu phụ", category: "food"},
    {id: "tomato", name: "Cà chua", category: "food"},
    {id: "vegetables", name: "Rau củ", category: "nutrition"},
    {id: "weight_control", name: "Kiểm soát cân nặng", category: "management"},
    {id: "wholegrain_bread", name: "Bánh mì ngũ cốc", category: "food"}
  ] AS row
  MERGE (n:DiabetesConcept {id: row.id})
  ON CREATE SET n += row
  MERGE (source)-[:MENTIONS]->(n)
  RETURN count(*) AS concept_count
}
CALL {
  WITH source
  UNWIND [
    {a: "glycemic_load", b: "portion_control", section: "gi"},
    {a: "glycemic_load", b: "glycemic_index", section: "gi"},
    {a: "fiber", b: "glucose_monitoring", section: "fiber", context: "supports glycemic and weight management"},
    {a: "fiber", b: "weight_control", section: "fiber", context: "supports glycemic and weight management"}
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
    {a: "vegetables", b: "fiber", section: "nutrition"},
    {a: "vegetables", b: "protein", section: "nutrition"},
    {a: "vegetables", b: "carbohydrate", section: "nutrition"},
    {a: "beetroot", b: "nitrate", section: "nitrate"},
    {a: "lettuce", b: "nitrate", section: "nitrate"},
    {a: "celery", b: "nitrate", section: "nitrate"},
    {a: "rhubarb", b: "nitrate", section: "nitrate"},
    {a: "spinach", b: "protein", section: "protein"},
    {a: "asparagus", b: "protein", section: "protein"},
    {a: "mustard_greens", b: "protein", section: "protein"},
    {a: "broccoli", b: "protein", section: "protein"},
    {a: "brussels_sprouts", b: "protein", section: "protein"},
    {a: "cauliflower", b: "protein", section: "protein"},
    {a: "carrot", b: "fiber", section: "fiber"},
    {a: "radish", b: "fiber", section: "fiber"},
    {a: "broccoli", b: "fiber", section: "fiber"},
    {a: "cabbage", b: "fiber", section: "fiber"},
    {a: "peas", b: "fiber", section: "fiber"},
    {a: "avocado", b: "fiber", section: "fiber"}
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
    {a: "diet", b: "vegetables", section: "nutrition"},
    {a: "diet", b: "low_gi_food", section: "gi"},
    {a: "low_gi_food", b: "cabbage", section: "gi"},
    {a: "low_gi_food", b: "asparagus", section: "gi"},
    {a: "low_gi_food", b: "broccoli", section: "gi"},
    {a: "low_gi_food", b: "cauliflower", section: "gi"},
    {a: "low_gi_food", b: "green_beans", section: "gi"},
    {a: "low_gi_food", b: "lettuce", section: "gi"},
    {a: "low_gi_food", b: "eggplant", section: "gi"},
    {a: "low_gi_food", b: "pepper", section: "gi"},
    {a: "low_gi_food", b: "snow_peas", section: "gi"},
    {a: "low_gi_food", b: "spinach", section: "gi"},
    {a: "low_gi_food", b: "celery", section: "gi"},
    {a: "high_gi_food", b: "potato", section: "gi", context: "boiled"},
    {a: "plant_protein", b: "lentils", section: "vegetarian"},
    {a: "plant_protein", b: "legumes", section: "vegetarian"},
    {a: "plant_protein", b: "peas", section: "vegetarian"},
    {a: "plant_protein", b: "almonds", section: "vegetarian"},
    {a: "plant_protein", b: "pumpkin_seeds", section: "vegetarian"},
    {a: "plant_protein", b: "amaranth", section: "vegetarian"},
    {a: "plant_protein", b: "quinoa", section: "vegetarian"},
    {a: "plant_protein", b: "wholegrain_bread", section: "vegetarian"},
    {a: "plant_protein", b: "soy_milk", section: "vegetarian"},
    {a: "plant_protein", b: "tofu", section: "vegetarian"},
    {a: "diet", b: "plant_protein", section: "vegetarian"}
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
    {a: "potato", b: "glycemic_index", section: "gi", value: 78, preparation: "boiled"},
    {a: "green_beans", b: "glycemic_index", section: "gi", value: 39, preparation: "chilled"},
    {a: "carrot", b: "glycemic_index", section: "gi", raw_value: 16, boiled_value: 41},
    {a: "broccoli", b: "glycemic_index", section: "gi", value: 10},
    {a: "tomato", b: "glycemic_index", section: "gi", value: 15}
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
    {a: "diet", b: "limit_sodium", section: "meals"},
    {a: "diet", b: "calorie_control", section: "meals"},
    {a: "diabetes", b: "diet", section: "meals"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MANAGED_BY {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_5
}
CALL {
  WITH source
  UNWIND [
    {a: "fiber", b: "constipation", section: "fiber"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:RISK_REDUCES {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_6
}
RETURN source.id AS source_id, concept_count,
       rel_count_1 + rel_count_2 + rel_count_3 + rel_count_4 + rel_count_5 + rel_count_6 AS fact_count;
