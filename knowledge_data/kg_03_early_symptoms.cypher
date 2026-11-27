// Neo4j 5.x / AuraDB: run as one Cypher statement.
// Source: https://www.vinmec.com/vie/bai-viet/dau-hieu-som-bao-hieu-benh-tieu-duong-vi
// Source-derived factual graph; not diagnostic or prescribing guidance.
// requires_review=true: verify before clinical use. Existing node metadata is preserved.
MERGE (source:DiabetesSource {id: "vinmec_diabetes_symptoms"})
SET source += {id: "vinmec_diabetes_symptoms", title: "Dấu hiệu sớm báo hiệu bệnh tiểu đường", url: "https://www.vinmec.com/vie/bai-viet/dau-hieu-som-bao-hieu-benh-tieu-duong-vi", publisher: "Vinmec", language: "vi", reference: "WebMD", updated_date: "2026-05-12"}
WITH source
CALL {
  WITH source
  UNWIND [
    {id: "a1c", name: "A1c", category: "test"},
    {id: "blurred_vision", name: "Mờ mắt", category: "symptom"},
    {id: "consult_doctor", name: "Tham khảo bác sĩ", category: "management"},
    {id: "dehydration", name: "Mất nước", category: "clinical_feature"},
    {id: "diabetes", name: "Đái tháo đường", category: "disease"},
    {id: "diet", name: "Ăn uống lành mạnh", category: "management"},
    {id: "dry_mouth", name: "Khô miệng", category: "symptom"},
    {id: "exercise", name: "Vận động", category: "management"},
    {id: "fatigue", name: "Mệt mỏi", category: "symptom"},
    {id: "fpg", name: "Glucose huyết tương lúc đói (FPG)", category: "test"},
    {id: "genetics", name: "Yếu tố di truyền", category: "risk_factor"},
    {id: "gestational", name: "Tiểu đường thai kỳ", category: "disease"},
    {id: "glucose_monitoring", name: "Theo dõi đường huyết", category: "management"},
    {id: "hunger", name: "Đói nhiều", category: "symptom"},
    {id: "hyperglycemia", name: "Tăng đường huyết", category: "condition"},
    {id: "insulin", name: "Insulin", category: "hormone"},
    {id: "itchy_skin", name: "Ngứa da", category: "symptom"},
    {id: "limb_numbness", name: "Tê hoặc đau chi", category: "symptom"},
    {id: "medication_therapy", name: "Điều trị bằng thuốc", category: "management"},
    {id: "no_prevention", name: "Chưa có cách phòng ngừa", category: "clinical_feature"},
    {id: "no_symptoms", name: "Thường không triệu chứng", category: "clinical_feature"},
    {id: "ogtt", name: "Nghiệm pháp dung nạp glucose đường uống (OGTT)", category: "test"},
    {id: "progressive_disease", name: "Bệnh có thể tiến triển", category: "clinical_feature"},
    {id: "rapid_onset", name: "Khởi phát triệu chứng nhanh", category: "clinical_feature"},
    {id: "rpg", name: "Đường huyết huyết tương ngẫu nhiên (RPG)", category: "test"},
    {id: "slow_healing", name: "Chậm lành vết thương", category: "symptom"},
    {id: "slow_onset", name: "Khởi phát âm thầm", category: "clinical_feature"},
    {id: "thirst", name: "Khát nhiều", category: "symptom"},
    {id: "type1", name: "Tiểu đường type 1", category: "disease"},
    {id: "type2", name: "Tiểu đường type 2", category: "disease"},
    {id: "urination", name: "Tiểu nhiều", category: "symptom"},
    {id: "weight_loss", name: "Sụt cân", category: "symptom"},
    {id: "yeast_infection", name: "Nhiễm nấm men", category: "symptom"}
  ] AS row
  MERGE (n:DiabetesConcept {id: row.id})
  ON CREATE SET n += row
  MERGE (source)-[:MENTIONS]->(n)
  RETURN count(*) AS concept_count
}
CALL {
  WITH source
  UNWIND [
    {a: "urination", b: "dehydration", section: "type1"},
    {a: "type2", b: "genetics", section: "prevention"}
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
    {a: "diabetes", b: "hyperglycemia", section: "early_signs"},
    {a: "type1", b: "rapid_onset", section: "type1"},
    {a: "type2", b: "no_symptoms", section: "type2"},
    {a: "type2", b: "slow_onset", section: "type2"},
    {a: "gestational", b: "no_symptoms", section: "gestational"},
    {a: "diabetes", b: "progressive_disease", section: "treatment"},
    {a: "type1", b: "no_prevention", section: "prevention"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:HAS_FEATURE {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_2
}
CALL {
  WITH source
  UNWIND [
    {a: "diabetes", b: "diet", section: "treatment"},
    {a: "diabetes", b: "exercise", section: "treatment"},
    {a: "diabetes", b: "glucose_monitoring", section: "treatment"},
    {a: "type1", b: "diet", section: "treatment"},
    {a: "type1", b: "exercise", section: "treatment"},
    {a: "type2", b: "diet", section: "treatment"},
    {a: "type2", b: "exercise", section: "treatment"},
    {a: "type2", b: "medication_therapy", section: "treatment"}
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
    {a: "type1", b: "hunger", section: "type1"},
    {a: "type1", b: "fatigue", section: "type1"},
    {a: "type1", b: "urination", section: "type1"},
    {a: "type1", b: "thirst", section: "type1"},
    {a: "type1", b: "dry_mouth", section: "type1"},
    {a: "type1", b: "itchy_skin", section: "type1"},
    {a: "type1", b: "weight_loss", section: "type1"},
    {a: "type1", b: "blurred_vision", section: "type1"},
    {a: "type2", b: "yeast_infection", section: "type2"},
    {a: "type2", b: "slow_healing", section: "type2"},
    {a: "type2", b: "limb_numbness", section: "type2"},
    {a: "gestational", b: "thirst", section: "gestational"},
    {a: "gestational", b: "urination", section: "gestational"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MAY_HAVE_SYMPTOM {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_4
}
CALL {
  WITH source
  UNWIND [
    {a: "type1", b: "insulin", section: "treatment"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MEDICATION_MENTIONED {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_5
}
CALL {
  WITH source
  UNWIND [
    {a: "diabetes", b: "consult_doctor", section: "diagnosis", context: "suspected symptoms"}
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
    {a: "type2", b: "diet", section: "prevention"},
    {a: "type2", b: "exercise", section: "prevention"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:RISK_REDUCED_BY {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_7
}
CALL {
  WITH source
  UNWIND [
    {a: "gestational", b: "ogtt", section: "gestational", requires_review: true, gestational_week: 28},
    {a: "diabetes", b: "a1c", section: "diagnosis", lookback_months_min: 2, lookback_months_max: 3, fasting_required: false},
    {a: "diabetes", b: "fpg", section: "diagnosis", fasting_hours_min: 8},
    {a: "diabetes", b: "ogtt", section: "diagnosis", post_load_hours: 2},
    {a: "diabetes", b: "rpg", section: "diagnosis", fasting_required: false}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:TEST_MENTIONED {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_8
}
RETURN source.id AS source_id, concept_count,
       rel_count_1 + rel_count_2 + rel_count_3 + rel_count_4 + rel_count_5 + rel_count_6 + rel_count_7 + rel_count_8 AS fact_count;
