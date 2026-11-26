// Neo4j 5.x / AuraDB — execute the entire import as ONE Cypher statement.
// Optional indexes/constraints (run separately if desired):
// CREATE CONSTRAINT diabetes_concept_id IF NOT EXISTS FOR (n:DiabetesConcept) REQUIRE n.id IS UNIQUE;
// CREATE CONSTRAINT diabetes_source_id IF NOT EXISTS FOR (s:DiabetesSource) REQUIRE s.id IS UNIQUE;
// Scope: one Vinmec article. No patient-specific prescriptions. Values marked requires_review
// must not be used as clinical criteria without verification; glucose test context is unspecified.
// section: overview = definition; prediabetes = prediabetes; type1 = type 1.
// Type 2 is mentioned only; no detailed type 2 knowledge is imported.
// Re-running this file sequentially updates existing facts; no DELETE or DROP.

MERGE (source:DiabetesSource {id: "vinmec_diabetes_types_part_1"})
SET source += {id: "vinmec_diabetes_types_part_1", title: "Các loại bệnh tiểu đường (Phần 1)", publisher: "Vinmec", url: "https://www.vinmec.com/vie/bai-viet/cac-loai-benh-tieu-duong-phan-1", published_date: "2024-11-21", reference: "WebMD", language: "vi"}
WITH source
CALL {
  WITH source
  UNWIND [
    {id: "diabetes", name: "Đái tháo đường", category: "disease"},
    {id: "prediabetes", name: "Tiền tiểu đường", category: "condition"},
    {id: "type1", name: "Tiểu đường type 1", category: "disease"},
    {id: "type2", name: "Tiểu đường type 2", category: "disease"},
    {id: "glucose", name: "Glucose", category: "substance"},
    {id: "insulin", name: "Insulin", category: "hormone"},
    {id: "pancreas", name: "Tuyến tụy", category: "organ"},
    {id: "hyperglycemia", name: "Tăng đường huyết", category: "condition"},
    {id: "autoimmunity", name: "Tự miễn", category: "mechanism"},
    {id: "genetics", name: "Yếu tố di truyền", category: "risk_factor"},
    {id: "insulin_cell_problem", name: "Rối loạn tế bào tạo insulin", category: "mechanism"},
    {id: "dark_skin", name: "Da sẫm màu", category: "symptom"},
    {id: "weight_change", name: "Thay đổi cân nặng", category: "symptom"},
    {id: "hunger", name: "Đói nhiều", category: "symptom"},
    {id: "weakness", name: "Suy yếu", category: "symptom"},
    {id: "fatigue", name: "Mệt mỏi", category: "symptom"},
    {id: "sweating", name: "Vã mồ hôi", category: "symptom"},
    {id: "blurred_vision", name: "Mờ mắt", category: "symptom"},
    {id: "slow_healing", name: "Chậm lành vết thương", category: "symptom"},
    {id: "skin_infection", name: "Nhiễm trùng da", category: "symptom"},
    {id: "gum_bleeding", name: "Chảy máu nướu", category: "symptom"},
    {id: "thirst", name: "Khát nhiều", category: "symptom"},
    {id: "urination", name: "Tiểu nhiều", category: "symptom"},
    {id: "weight_loss", name: "Sụt cân", category: "symptom"},
    {id: "fruity_breath", name: "Hơi thở mùi trái cây", category: "warning_sign"},
    {id: "dry_flushed_skin", name: "Da khô hoặc đỏ", category: "warning_sign"},
    {id: "nausea", name: "Buồn nôn", category: "warning_sign"},
    {id: "dyspnea", name: "Khó thở", category: "warning_sign"},
    {id: "poor_concentration", name: "Khó tập trung", category: "warning_sign"},
    {id: "confusion", name: "Lú lẫn", category: "warning_sign"},
    {id: "vomiting", name: "Nôn", category: "warning_sign"},
    {id: "abdominal_pain", name: "Đau bụng", category: "warning_sign"},
    {id: "coma", name: "Hôn mê tiểu đường", category: "complication"},
    {id: "heart_damage", name: "Tổn thương tim", category: "complication"},
    {id: "kidney_damage", name: "Tổn thương thận", category: "complication"},
    {id: "nerve_damage", name: "Tổn thương thần kinh", category: "complication"},
    {id: "retinopathy", name: "Bệnh võng mạc", category: "complication"},
    {id: "neuropathy", name: "Bệnh thần kinh", category: "complication"},
    {id: "nephropathy", name: "Bệnh thận", category: "complication"},
    {id: "heart_disease", name: "Bệnh tim", category: "complication"},
    {id: "stroke", name: "Đột quỵ", category: "complication"},
    {id: "exercise", name: "Vận động", category: "management"},
    {id: "diet", name: "Ăn uống lành mạnh", category: "management"},
    {id: "weight_control", name: "Kiểm soát cân nặng", category: "management"},
    {id: "stress_control", name: "Giảm căng thẳng", category: "management"},
    {id: "quit_smoking", name: "Bỏ thuốc lá", category: "management"},
    {id: "glucose_monitoring", name: "Theo dõi đường huyết", category: "management"},
    {id: "meal_planning", name: "Lập kế hoạch bữa ăn", category: "management"},
    {id: "insulin_injection", name: "Tiêm insulin dưới da", category: "treatment"},
    {id: "syringe", name: "Ống tiêm", category: "device"},
    {id: "pen", name: "Bút tiêm", category: "device"},
    {id: "jet", name: "Máy tiêm phun", category: "device"},
    {id: "pump", name: "Bơm insulin", category: "device"},
    {id: "rpg", name: "Đường huyết huyết tương ngẫu nhiên (RPG)", category: "test"},
    {id: "a1c", name: "A1c", category: "test"},
    {id: "acarbose", name: "Acarbose", category: "medication"},
    {id: "metformin", name: "Metformin", category: "medication"},
    {id: "pramlintide", name: "Pramlintide", category: "medication"},
    {id: "normal_glucose_range", name: "Khoảng đường huyết bình thường", category: "measurement", min_value: 70, max_value: 99, unit: "mg/dL", requires_review: true},
    {id: "prediabetes_glucose_range", name: "Khoảng đường huyết tiền tiểu đường", category: "measurement", min_value: 110, max_value: 125, unit: "mg/dL", requires_review: true},
    {id: "no_symptoms", name: "Thường không triệu chứng", category: "clinical_feature"},
    {id: "rapid_onset", name: "Khởi phát triệu chứng nhanh", category: "clinical_feature", onset: "days_to_weeks"},
    {id: "no_prevention", name: "Chưa có cách phòng ngừa", category: "clinical_feature"},
    {id: "urgent_care", name: "Khám ngay", category: "care_action"},
    {id: "no_cure", name: "Không chữa khỏi", category: "clinical_feature"}
  ] AS row
  MERGE (n:DiabetesConcept {id: row.id})
  SET n += row
  MERGE (source)-[:MENTIONS]->(n)
  RETURN count(*) AS concept_count
}
CALL {
  WITH source
  UNWIND [
    {a: "diabetes", b: "type1", section: "type1"},
    {a: "diabetes", b: "type2", section: "prediabetes"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:HAS_SUBTYPE {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_1
}
CALL {
  WITH source
  UNWIND [
    {a: "prediabetes", b: "type2", section: "prediabetes"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MAY_PROGRESS_TO {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_2
}
CALL {
  WITH source
  UNWIND [
    {a: "diabetes", b: "hyperglycemia", section: "overview", context: "untreated"},
    {a: "diabetes", b: "no_cure", section: "overview", requires_review: true},
    {a: "prediabetes", b: "no_symptoms", section: "prediabetes"},
    {a: "type1", b: "rapid_onset", section: "type1"},
    {a: "type1", b: "no_prevention", section: "type1", requires_review: true}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:HAS_FEATURE {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_3
}
CALL {
  WITH source
  UNWIND [
    {a: "pancreas", b: "insulin", section: "overview"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:PRODUCES {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_4
}
CALL {
  WITH source
  UNWIND [
    {a: "insulin", b: "glucose", section: "overview"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:REGULATES {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_5
}
CALL {
  WITH source
  UNWIND [
    {a: "glucose", b: "normal_glucose_range", section: "prediabetes", requires_review: true, test_context: "unspecified"},
    {a: "prediabetes", b: "prediabetes_glucose_range", section: "prediabetes", requires_review: true, test_context: "unspecified"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:HAS_REPORTED_RANGE {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_6
}
CALL {
  WITH source
  UNWIND [
    {a: "prediabetes", b: "dark_skin", section: "prediabetes", location: "cổ, nách, bẹn"},
    {a: "prediabetes", b: "weight_change", section: "prediabetes", frequency: "rare"},
    {a: "prediabetes", b: "hunger", section: "prediabetes", frequency: "rare"},
    {a: "prediabetes", b: "weakness", section: "prediabetes", frequency: "rare"},
    {a: "prediabetes", b: "fatigue", section: "prediabetes", frequency: "rare"},
    {a: "prediabetes", b: "sweating", section: "prediabetes", frequency: "rare"},
    {a: "prediabetes", b: "blurred_vision", section: "prediabetes", frequency: "rare"},
    {a: "prediabetes", b: "slow_healing", section: "prediabetes", frequency: "rare"},
    {a: "prediabetes", b: "skin_infection", section: "prediabetes", frequency: "rare"},
    {a: "prediabetes", b: "gum_bleeding", section: "prediabetes", frequency: "rare"},
    {a: "type1", b: "thirst", section: "type1"},
    {a: "type1", b: "hunger", section: "type1"},
    {a: "type1", b: "urination", section: "type1"},
    {a: "type1", b: "blurred_vision", section: "type1"},
    {a: "type1", b: "fatigue", section: "type1"},
    {a: "type1", b: "weight_loss", section: "type1"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MAY_HAVE_SYMPTOM {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_7
}
CALL {
  WITH source
  UNWIND [
    {a: "prediabetes", b: "heart_damage", section: "prediabetes"},
    {a: "prediabetes", b: "kidney_damage", section: "prediabetes"},
    {a: "prediabetes", b: "nerve_damage", section: "prediabetes"},
    {a: "type1", b: "coma", section: "type1"},
    {a: "type1", b: "retinopathy", section: "type1"},
    {a: "type1", b: "neuropathy", section: "type1"},
    {a: "type1", b: "nephropathy", section: "type1"},
    {a: "type1", b: "heart_disease", section: "type1"},
    {a: "type1", b: "stroke", section: "type1"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MAY_HAVE_COMPLICATION {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_8
}
CALL {
  WITH source
  UNWIND [
    {a: "prediabetes", b: "exercise", section: "prediabetes"},
    {a: "prediabetes", b: "diet", section: "prediabetes"},
    {a: "prediabetes", b: "weight_control", section: "prediabetes"},
    {a: "prediabetes", b: "stress_control", section: "prediabetes"},
    {a: "prediabetes", b: "quit_smoking", section: "prediabetes"},
    {a: "type1", b: "glucose_monitoring", section: "type1"},
    {a: "type1", b: "meal_planning", section: "type1"},
    {a: "type1", b: "exercise", section: "type1"},
    {a: "type1", b: "insulin_injection", section: "type1"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MANAGED_BY {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_9
}
CALL {
  WITH source
  UNWIND [
    {a: "prediabetes", b: "acarbose", section: "prediabetes", context: "clinician_consideration_if_high_risk_or_lifestyle_not_feasible", requires_review: true},
    {a: "prediabetes", b: "metformin", section: "prediabetes", context: "clinician_consideration_if_high_risk_or_lifestyle_not_feasible", requires_review: true},
    {a: "type1", b: "pramlintide", section: "type1", context: "when_needed_under_clinician_care", requires_review: true},
    {a: "type1", b: "metformin", section: "type1", context: "when_needed_under_clinician_care", requires_review: true}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MEDICATION_MENTIONED {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_10
}
CALL {
  WITH source
  UNWIND [
    {a: "type1", b: "autoimmunity", section: "type1"},
    {a: "type1", b: "genetics", section: "type1"},
    {a: "type1", b: "insulin_cell_problem", section: "type1"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:ASSOCIATED_WITH {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_11
}
CALL {
  WITH source
  UNWIND [
    {a: "autoimmunity", b: "pancreas", section: "type1"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:AFFECTS {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_12
}
CALL {
  WITH source
  UNWIND [
    {a: "type1", b: "fruity_breath", section: "type1"},
    {a: "type1", b: "dry_flushed_skin", section: "type1"},
    {a: "type1", b: "nausea", section: "type1"},
    {a: "type1", b: "dyspnea", section: "type1"},
    {a: "type1", b: "poor_concentration", section: "type1"},
    {a: "type1", b: "confusion", section: "type1"},
    {a: "type1", b: "vomiting", section: "type1"},
    {a: "type1", b: "abdominal_pain", section: "type1"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:HAS_WARNING_SIGN {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_13
}
CALL {
  WITH source
  UNWIND [
    {a: "fruity_breath", b: "urgent_care", section: "type1", context: "type1_warning_sign"},
    {a: "dry_flushed_skin", b: "urgent_care", section: "type1", context: "type1_warning_sign"},
    {a: "nausea", b: "urgent_care", section: "type1", context: "type1_warning_sign"},
    {a: "dyspnea", b: "urgent_care", section: "type1", context: "type1_warning_sign"},
    {a: "poor_concentration", b: "urgent_care", section: "type1", context: "type1_warning_sign"},
    {a: "confusion", b: "urgent_care", section: "type1", context: "type1_warning_sign"},
    {a: "vomiting", b: "urgent_care", section: "type1", context: "type1_warning_sign"},
    {a: "abdominal_pain", b: "urgent_care", section: "type1", context: "type1_warning_sign"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:REQUIRES_ACTION {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_14
}
CALL {
  WITH source
  UNWIND [
    {a: "type1", b: "rpg", section: "type1", purpose: "diagnostic_evaluation"},
    {a: "type1", b: "a1c", section: "type1", purpose: "glycemic_control", lookback_months: 3}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:TEST_MENTIONED {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_15
}
CALL {
  WITH source
  UNWIND [
    {a: "insulin_injection", b: "syringe", section: "type1"},
    {a: "insulin_injection", b: "pen", section: "type1"},
    {a: "insulin_injection", b: "jet", section: "type1"},
    {a: "insulin_injection", b: "pump", section: "type1"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:DELIVERED_WITH {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_16
}
RETURN source.id AS source_id, concept_count,
       rel_count_1 + rel_count_2 + rel_count_3 + rel_count_4 + rel_count_5 + rel_count_6 + rel_count_7 + rel_count_8 + rel_count_9 + rel_count_10 + rel_count_11 + rel_count_12 + rel_count_13 + rel_count_14 + rel_count_15 + rel_count_16 AS fact_count;

// Verification (run separately):
// MATCH (s:DiabetesSource {id: "vinmec_diabetes_types_part_1"})-[:MENTIONS]->(n) RETURN count(n) AS concepts;
// MATCH (a:DiabetesConcept)-[r]->(b:DiabetesConcept) WHERE r.source_id = "vinmec_diabetes_types_part_1" RETURN a.name, type(r), b.name, r.section;
// MATCH (a:DiabetesConcept {id: "type1"})-[r]->(b:DiabetesConcept) WHERE r.source_id = "vinmec_diabetes_types_part_1" RETURN a,r,b;
