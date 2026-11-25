// Neo4j 5.x / AuraDB: run as one Cypher statement.
// Source: https://www.vinmec.com/vie/bai-viet/tong-quan-ve-benh-dai-thao-duong-vi
// Source-derived factual graph; not diagnostic or prescribing guidance.
// requires_review=true: verify before clinical use. Existing node metadata is preserved.
MERGE (source:DiabetesSource {id: "vinmec_diabetes_overview"})
SET source += {id: "vinmec_diabetes_overview", title: "Tổng quan về bệnh đái tháo đường", url: "https://www.vinmec.com/vie/bai-viet/tong-quan-ve-benh-dai-thao-duong-vi", publisher: "Vinmec", language: "vi"}
WITH source
CALL {
  WITH source
  UNWIND [
    {id: "a1c", name: "A1c", category: "test"},
    {id: "amputation", name: "Cắt cụt chi", category: "complication"},
    {id: "atherosclerotic_cvd", name: "Bệnh tim mạch do xơ vữa", category: "risk_factor"},
    {id: "beta_cell_decline", name: "Suy giảm chức năng tế bào beta", category: "mechanism"},
    {id: "beta_cell_destruction", name: "Phá hủy tế bào beta tụy", category: "mechanism"},
    {id: "blindness", name: "Mù lòa", category: "complication"},
    {id: "blurred_vision", name: "Mờ mắt", category: "symptom"},
    {id: "bp_control", name: "Kiểm soát huyết áp", category: "management"},
    {id: "central_obesity", name: "Béo bụng", category: "risk_factor"},
    {id: "coronary_disease", name: "Bệnh động mạch vành", category: "complication"},
    {id: "diabetes", name: "Đái tháo đường", category: "disease"},
    {id: "dyslipidemia", name: "Rối loạn lipid máu", category: "risk_factor"},
    {id: "erectile_dysfunction", name: "Rối loạn cương dương", category: "complication"},
    {id: "eye_check", name: "Khám mắt định kỳ", category: "management"},
    {id: "family_history", name: "Tiền sử gia đình", category: "risk_factor"},
    {id: "fatigue", name: "Mệt mỏi", category: "symptom"},
    {id: "foot_check", name: "Kiểm tra bàn chân", category: "management"},
    {id: "fpg", name: "Glucose huyết tương lúc đói (FPG)", category: "test"},
    {id: "gestational", name: "Tiểu đường thai kỳ", category: "disease"},
    {id: "glucose_monitoring", name: "Theo dõi đường huyết", category: "management"},
    {id: "heart_disease", name: "Bệnh tim", category: "complication"},
    {id: "hunger", name: "Đói nhiều", category: "symptom"},
    {id: "hyperglycemia", name: "Tăng đường huyết", category: "condition"},
    {id: "hypertension", name: "Tăng huyết áp", category: "risk_factor"},
    {id: "inactivity", name: "Ít vận động", category: "risk_factor"},
    {id: "infection", name: "Nhiễm khuẩn", category: "complication"},
    {id: "insulin_deficiency", name: "Thiếu insulin", category: "mechanism"},
    {id: "insulin_resistance", name: "Đề kháng insulin", category: "mechanism"},
    {id: "kidney_damage", name: "Tổn thương thận", category: "complication"},
    {id: "limb_numbness", name: "Tê hoặc đau chi", category: "symptom"},
    {id: "lipid_control", name: "Kiểm soát lipid máu", category: "management"},
    {id: "myocardial_infarction", name: "Nhồi máu cơ tim", category: "complication"},
    {id: "neonatal", name: "Tiểu đường sơ sinh", category: "disease"},
    {id: "neuropathy", name: "Bệnh thần kinh", category: "complication"},
    {id: "obesity", name: "Béo phì", category: "risk_factor"},
    {id: "ogtt", name: "Nghiệm pháp dung nạp glucose đường uống (OGTT)", category: "test"},
    {id: "pcos", name: "Hội chứng buồng trứng đa nang", category: "disease"},
    {id: "peripheral_neuropathy", name: "Bệnh thần kinh ngoại biên", category: "complication"},
    {id: "prediabetes", name: "Tiền tiểu đường", category: "condition"},
    {id: "renal_failure", name: "Suy thận", category: "complication"},
    {id: "retinopathy", name: "Bệnh võng mạc", category: "complication"},
    {id: "rpg", name: "Đường huyết huyết tương ngẫu nhiên (RPG)", category: "test"},
    {id: "screening", name: "Tầm soát đái tháo đường", category: "management"},
    {id: "secondary", name: "Tiểu đường thứ phát", category: "disease"},
    {id: "slow_healing", name: "Chậm lành vết thương", category: "symptom"},
    {id: "stroke", name: "Đột quỵ", category: "complication"},
    {id: "thirst", name: "Khát nhiều", category: "symptom"},
    {id: "type1", name: "Tiểu đường type 1", category: "disease"},
    {id: "type2", name: "Tiểu đường type 2", category: "disease"},
    {id: "urination", name: "Tiểu nhiều", category: "symptom"},
    {id: "weight_loss", name: "Sụt cân", category: "symptom"}
  ] AS row
  MERGE (n:DiabetesConcept {id: row.id})
  ON CREATE SET n += row
  MERGE (source)-[:MENTIONS]->(n)
  RETURN count(*) AS concept_count
}
CALL {
  WITH source
  UNWIND [
    {a: "type1", b: "beta_cell_destruction", section: "classification"},
    {a: "type1", b: "insulin_deficiency", section: "classification"},
    {a: "type2", b: "beta_cell_decline", section: "classification"},
    {a: "type2", b: "insulin_resistance", section: "classification"},
    {a: "retinopathy", b: "hyperglycemia", section: "eye"},
    {a: "retinopathy", b: "hypertension", section: "eye"},
    {a: "retinopathy", b: "dyslipidemia", section: "eye"},
    {a: "diabetes", b: "inactivity", section: "screening"},
    {a: "diabetes", b: "family_history", section: "screening"},
    {a: "diabetes", b: "hypertension", section: "screening"},
    {a: "diabetes", b: "dyslipidemia", section: "screening"},
    {a: "diabetes", b: "central_obesity", section: "screening"},
    {a: "diabetes", b: "pcos", section: "screening"},
    {a: "diabetes", b: "gestational", section: "screening"},
    {a: "diabetes", b: "insulin_resistance", section: "screening"},
    {a: "diabetes", b: "obesity", section: "screening"},
    {a: "diabetes", b: "atherosclerotic_cvd", section: "screening"},
    {a: "diabetes", b: "prediabetes", section: "screening"}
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
    {a: "diabetes", b: "type1", section: "classification"},
    {a: "diabetes", b: "type2", section: "classification"},
    {a: "diabetes", b: "gestational", section: "classification"},
    {a: "diabetes", b: "secondary", section: "classification"},
    {a: "diabetes", b: "neonatal", section: "classification"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:HAS_SUBTYPE {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_2
}
CALL {
  WITH source
  UNWIND [
    {a: "diabetes", b: "glucose_monitoring", section: "complication_prevention"},
    {a: "diabetes", b: "bp_control", section: "complication_prevention"},
    {a: "diabetes", b: "lipid_control", section: "complication_prevention"},
    {a: "diabetes", b: "foot_check", section: "complication_prevention"},
    {a: "diabetes", b: "eye_check", section: "complication_prevention"}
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
    {a: "diabetes", b: "heart_disease", section: "complications"},
    {a: "diabetes", b: "stroke", section: "complications"},
    {a: "diabetes", b: "myocardial_infarction", section: "complications"},
    {a: "diabetes", b: "coronary_disease", section: "complications"},
    {a: "diabetes", b: "kidney_damage", section: "complications"},
    {a: "diabetes", b: "renal_failure", section: "complications"},
    {a: "diabetes", b: "neuropathy", section: "complications"},
    {a: "diabetes", b: "peripheral_neuropathy", section: "complications"},
    {a: "diabetes", b: "retinopathy", section: "complications"},
    {a: "diabetes", b: "blindness", section: "complications"},
    {a: "diabetes", b: "infection", section: "complications"},
    {a: "diabetes", b: "amputation", section: "complications"},
    {a: "neuropathy", b: "erectile_dysfunction", section: "neuropathy"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MAY_HAVE_COMPLICATION {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_4
}
CALL {
  WITH source
  UNWIND [
    {a: "diabetes", b: "urination", section: "symptoms"},
    {a: "diabetes", b: "thirst", section: "symptoms"},
    {a: "diabetes", b: "hunger", section: "symptoms"},
    {a: "diabetes", b: "fatigue", section: "symptoms"},
    {a: "diabetes", b: "blurred_vision", section: "symptoms"},
    {a: "diabetes", b: "slow_healing", section: "symptoms"},
    {a: "type1", b: "weight_loss", section: "symptoms"},
    {a: "type2", b: "limb_numbness", section: "symptoms"},
    {a: "peripheral_neuropathy", b: "limb_numbness", section: "neuropathy"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MAY_HAVE_SYMPTOM {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_5
}
CALL {
  WITH source
  UNWIND [
    {a: "diabetes", b: "screening", section: "screening", requires_review: true, context: "risk-based; historical age and BMI criteria should be verified"}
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
    {a: "diabetes", b: "fpg", section: "diagnosis", requires_review: true, min_value: 126, unit: "mg/dL", fasting_hours_min: 8, context: "confirm per current clinical guidance"},
    {a: "diabetes", b: "ogtt", section: "diagnosis", requires_review: true, min_value: 200, unit: "mg/dL", glucose_load_g: 75, post_load_hours: 2, context: "confirm per current clinical guidance"},
    {a: "diabetes", b: "a1c", section: "diagnosis", requires_review: true, min_value: 6.5, unit: "%", context: "standardized laboratory; confirm per current guidance"},
    {a: "diabetes", b: "rpg", section: "diagnosis", requires_review: true, min_value: 200, unit: "mg/dL", context: "source wording on symptoms and repeat testing is ambiguous; verify before diagnostic use"},
    {a: "prediabetes", b: "fpg", section: "prediabetes_diagnosis", requires_review: true, min_value: 100, max_value: 125, unit: "mg/dL", fasting_hours_min: 8},
    {a: "prediabetes", b: "ogtt", section: "prediabetes_diagnosis", requires_review: true, min_value: 140, max_value: 199, unit: "mg/dL", glucose_load_g: 75, post_load_hours: 2},
    {a: "prediabetes", b: "a1c", section: "prediabetes_diagnosis", requires_review: true, min_value: 5.7, max_value: 6.4, unit: "%"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:TEST_MENTIONED {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_7
}
RETURN source.id AS source_id, concept_count,
       rel_count_1 + rel_count_2 + rel_count_3 + rel_count_4 + rel_count_5 + rel_count_6 + rel_count_7 AS fact_count;
