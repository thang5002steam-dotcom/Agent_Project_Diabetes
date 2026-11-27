// Neo4j 5.x / AuraDB: run as one Cypher statement.
// Source: https://www.vinmec.com/vie/bai-viet/cac-loai-thao-moc-va-bo-sung-cho-benh-tieu-duong-vi
// Source-derived factual graph; not diagnostic or prescribing guidance.
// requires_review=true: verify before clinical use. Existing node metadata is preserved.
MERGE (source:DiabetesSource {id: "vinmec_diabetes_supplements"})
SET source += {id: "vinmec_diabetes_supplements", title: "Các loại thảo mộc và bổ sung cho bệnh tiểu đường", url: "https://www.vinmec.com/vie/bai-viet/cac-loai-thao-moc-va-bo-sung-cho-benh-tieu-duong-vi", publisher: "Vinmec", language: "vi", reference: "Healthline", updated_date: "2024-07-22"}
WITH source
CALL {
  WITH source
  UNWIND [
    {id: "alpha_lipoic_acid", name: "Axit alpha-lipoic", category: "supplement"},
    {id: "benfotiamine", name: "Benfotiamine", category: "supplement"},
    {id: "bitter_melon", name: "Mướp đắng", category: "supplement"},
    {id: "chromium", name: "Crom", category: "supplement"},
    {id: "cinnamon", name: "Quế", category: "supplement"},
    {id: "consult_doctor", name: "Tham khảo bác sĩ", category: "management"},
    {id: "diabetes", name: "Đái tháo đường", category: "disease"},
    {id: "diet", name: "Ăn uống lành mạnh", category: "management"},
    {id: "digestive_discomfort", name: "Rối loạn tiêu hóa", category: "condition"},
    {id: "egcg", name: "EGCG", category: "substance"},
    {id: "exercise", name: "Vận động", category: "management"},
    {id: "fiber", name: "Chất xơ", category: "nutrition"},
    {id: "fpg", name: "Glucose huyết tương lúc đói (FPG)", category: "test"},
    {id: "fructosamine", name: "Fructosamine", category: "substance"},
    {id: "ginseng", name: "Nhân sâm", category: "supplement"},
    {id: "green_tea", name: "Trà xanh", category: "supplement"},
    {id: "heart_disease", name: "Bệnh tim", category: "complication"},
    {id: "hyperglycemia", name: "Tăng đường huyết", category: "condition"},
    {id: "hypoglycemia", name: "Hạ đường huyết", category: "condition"},
    {id: "insulin", name: "Insulin", category: "hormone"},
    {id: "insulin_resistance", name: "Đề kháng insulin", category: "mechanism"},
    {id: "kidney_damage", name: "Tổn thương thận", category: "complication"},
    {id: "magnesium", name: "Magiê", category: "supplement"},
    {id: "medication_therapy", name: "Điều trị bằng thuốc", category: "management"},
    {id: "oxidative_stress", name: "Stress oxy hóa", category: "substance"},
    {id: "polyphenols", name: "Polyphenol", category: "substance"},
    {id: "protein", name: "Protein", category: "nutrition"},
    {id: "resveratrol", name: "Resveratrol", category: "supplement"},
    {id: "soybean", name: "Đỗ tương", category: "food"},
    {id: "thiamine", name: "Vitamin B1", category: "supplement"},
    {id: "weight_control", name: "Kiểm soát cân nặng", category: "management"}
  ] AS row
  MERGE (n:DiabetesConcept {id: row.id})
  ON CREATE SET n += row
  MERGE (source)-[:MENTIONS]->(n)
  RETURN count(*) AS concept_count
}
CALL {
  WITH source
  UNWIND [
    {a: "thiamine", b: "heart_disease", section: "thiamine", requires_review: true, context: "low levels"}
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
    {a: "green_tea", b: "polyphenols", section: "green_tea"},
    {a: "green_tea", b: "egcg", section: "green_tea"},
    {a: "soybean", b: "fiber", section: "soybean"},
    {a: "soybean", b: "protein", section: "soybean"}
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
    {a: "diabetes", b: "diet", section: "background"},
    {a: "diabetes", b: "exercise", section: "background"},
    {a: "diabetes", b: "weight_control", section: "background"},
    {a: "diabetes", b: "medication_therapy", section: "background"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MANAGED_BY {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_3
}
CALL {
  WITH source
  UNWIND [
    {a: "chromium", b: "hypoglycemia", section: "chromium", requires_review: true, context: "excessive intake"},
    {a: "chromium", b: "kidney_damage", section: "chromium", requires_review: true, context: "excessive intake"},
    {a: "alpha_lipoic_acid", b: "hypoglycemia", section: "ala", requires_review: true},
    {a: "bitter_melon", b: "digestive_discomfort", section: "bitter_melon", requires_review: true}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MAY_HAVE_ADVERSE_EFFECT {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_4
}
CALL {
  WITH source
  UNWIND [
    {a: "cinnamon", b: "fpg", section: "cinnamon", requires_review: true, direction: "lower"},
    {a: "chromium", b: "hyperglycemia", section: "chromium", requires_review: true, direction: "lower"},
    {a: "benfotiamine", b: "diabetes", section: "thiamine", requires_review: true, context: "complication prevention studied"},
    {a: "alpha_lipoic_acid", b: "oxidative_stress", section: "ala", requires_review: true, direction: "lower"},
    {a: "alpha_lipoic_acid", b: "insulin_resistance", section: "ala", requires_review: true, direction: "lower"},
    {a: "alpha_lipoic_acid", b: "fpg", section: "ala", requires_review: true, direction: "lower"},
    {a: "bitter_melon", b: "fructosamine", section: "bitter_melon", requires_review: true, context: "type2 study"},
    {a: "green_tea", b: "hyperglycemia", section: "green_tea", requires_review: true},
    {a: "green_tea", b: "insulin", section: "green_tea", requires_review: true},
    {a: "resveratrol", b: "oxidative_stress", section: "resveratrol", requires_review: true, context: "animal research"},
    {a: "resveratrol", b: "hyperglycemia", section: "resveratrol", requires_review: true, context: "animal research"},
    {a: "magnesium", b: "insulin_resistance", section: "magnesium", requires_review: true},
    {a: "ginseng", b: "hyperglycemia", section: "ginseng", requires_review: true},
    {a: "soybean", b: "weight_control", section: "soybean", requires_review: true}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:POTENTIAL_EFFECT_ON {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_5
}
CALL {
  WITH source
  UNWIND [
    {a: "diabetes", b: "consult_doctor", section: "supplements", context: "before taking supplements"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:REQUIRES_ACTION {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_6
}
CALL {
  WITH source
  UNWIND [
    {a: "diabetes", b: "cinnamon", section: "supplements", requires_review: true, context: "reported in source; not established treatment or substitute for medication"},
    {a: "diabetes", b: "chromium", section: "supplements", requires_review: true, context: "reported in source; not established treatment or substitute for medication"},
    {a: "diabetes", b: "thiamine", section: "supplements", requires_review: true, context: "reported in source; not established treatment or substitute for medication"},
    {a: "diabetes", b: "benfotiamine", section: "supplements", requires_review: true, context: "reported in source; not established treatment or substitute for medication"},
    {a: "diabetes", b: "alpha_lipoic_acid", section: "supplements", requires_review: true, context: "reported in source; not established treatment or substitute for medication"},
    {a: "diabetes", b: "bitter_melon", section: "supplements", requires_review: true, context: "reported in source; not established treatment or substitute for medication"},
    {a: "diabetes", b: "green_tea", section: "supplements", requires_review: true, context: "reported in source; not established treatment or substitute for medication"},
    {a: "diabetes", b: "resveratrol", section: "supplements", requires_review: true, context: "reported in source; not established treatment or substitute for medication"},
    {a: "diabetes", b: "magnesium", section: "supplements", requires_review: true, context: "reported in source; not established treatment or substitute for medication"},
    {a: "diabetes", b: "ginseng", section: "supplements", requires_review: true, context: "reported in source; not established treatment or substitute for medication"},
    {a: "diabetes", b: "soybean", section: "supplements", requires_review: true, context: "reported in source; not established treatment or substitute for medication"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:SUPPLEMENT_MENTIONED {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_7
}
RETURN source.id AS source_id, concept_count,
       rel_count_1 + rel_count_2 + rel_count_3 + rel_count_4 + rel_count_5 + rel_count_6 + rel_count_7 AS fact_count;
