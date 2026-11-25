// Neo4j 5.x / AuraDB: run as one Cypher statement.
// Source: https://www.vinmec.com/vie/bai-viet/cac-loai-benh-tieu-duong-phan-2
// Source-derived factual graph; not diagnostic or prescribing guidance.
// requires_review=true: verify before clinical use. Existing node metadata is preserved.
MERGE (source:DiabetesSource {id: "vinmec_diabetes_types_part_2"})
SET source += {id: "vinmec_diabetes_types_part_2", title: "Các loại bệnh tiểu đường (Phần 2)", url: "https://www.vinmec.com/vie/bai-viet/cac-loai-benh-tieu-duong-phan-2", publisher: "Vinmec", language: "vi", reference: "WebMD"}
WITH source
CALL {
  WITH source
  UNWIND [
    {id: "a1c", name: "A1c", category: "test"},
    {id: "acromegaly", name: "Bệnh to đầu chi", category: "disease"},
    {id: "atypical_youth", name: "Người trẻ không có đặc điểm type 1 hoặc type 2", category: "clinical_feature"},
    {id: "autoimmunity", name: "Tự miễn", category: "mechanism"},
    {id: "cesarean", name: "Mổ lấy thai", category: "complication"},
    {id: "cushing", name: "Hội chứng Cushing", category: "disease"},
    {id: "cystic_fibrosis", name: "Xơ nang", category: "disease"},
    {id: "diabetes", name: "Đái tháo đường", category: "disease"},
    {id: "diet", name: "Ăn uống lành mạnh", category: "management"},
    {id: "early_infant_onset", name: "Khởi phát trước 6 tháng tuổi", category: "clinical_feature"},
    {id: "environment", name: "Yếu tố môi trường", category: "risk_factor"},
    {id: "exercise", name: "Vận động", category: "management"},
    {id: "fetal_overgrowth", name: "Thai phát triển quá lớn", category: "complication"},
    {id: "genetics", name: "Yếu tố di truyền", category: "risk_factor"},
    {id: "gestational", name: "Tiểu đường thai kỳ", category: "disease"},
    {id: "gestational_weight", name: "Kiểm soát tăng cân thai kỳ", category: "management"},
    {id: "glucose_challenge", name: "Xét nghiệm thử thách glucose", category: "test"},
    {id: "heart_disease", name: "Bệnh tim", category: "complication"},
    {id: "hormone_disorder", name: "Rối loạn nội tiết", category: "mechanism"},
    {id: "insulin", name: "Insulin", category: "hormone"},
    {id: "insulin_deficiency", name: "Thiếu insulin", category: "mechanism"},
    {id: "insulin_resistance", name: "Đề kháng insulin", category: "mechanism"},
    {id: "iron_overload", name: "Thừa sắt", category: "mechanism"},
    {id: "kidney_damage", name: "Tổn thương thận", category: "complication"},
    {id: "meal_planning", name: "Lập kế hoạch bữa ăn", category: "management"},
    {id: "medication_therapy", name: "Điều trị bằng thuốc", category: "management"},
    {id: "mild_fasting_hyperglycemia", name: "Tăng nhẹ đường huyết lúc đói", category: "clinical_feature"},
    {id: "mody", name: "Tiểu đường khởi phát ở người trẻ", category: "disease"},
    {id: "monogenic", name: "Tiểu đường đơn gen", category: "disease"},
    {id: "neonatal", name: "Tiểu đường sơ sinh", category: "disease"},
    {id: "nerve_damage", name: "Tổn thương thần kinh", category: "complication"},
    {id: "newborn_breathing_difficulty", name: "Trẻ khó thở khi sinh", category: "complication"},
    {id: "no_symptoms", name: "Thường không triệu chứng", category: "clinical_feature"},
    {id: "obesity", name: "Béo phì", category: "risk_factor"},
    {id: "offspring_diabetes", name: "Nguy cơ tiểu đường ở con", category: "complication"},
    {id: "offspring_obesity", name: "Nguy cơ béo phì ở con", category: "complication"},
    {id: "ogtt", name: "Nghiệm pháp dung nạp glucose đường uống (OGTT)", category: "test"},
    {id: "pancreatic_disorder", name: "Rối loạn tuyến tụy", category: "mechanism"},
    {id: "pcos", name: "Hội chứng buồng trứng đa nang", category: "disease"},
    {id: "postpartum_resolution", name: "Có thể hết sau sinh", category: "clinical_feature"},
    {id: "pregnancy", name: "Mang thai", category: "risk_factor"},
    {id: "rapid_onset", name: "Khởi phát triệu chứng nhanh", category: "clinical_feature"},
    {id: "retinopathy", name: "Bệnh võng mạc", category: "complication"},
    {id: "secondary", name: "Tiểu đường thứ phát", category: "disease"},
    {id: "single_gene_mutation", name: "Đột biến một gen", category: "mechanism"},
    {id: "slow_onset", name: "Khởi phát âm thầm", category: "clinical_feature"},
    {id: "steroid", name: "Steroid", category: "medication"},
    {id: "stroke", name: "Đột quỵ", category: "complication"},
    {id: "thirst", name: "Khát nhiều", category: "symptom"},
    {id: "type1", name: "Tiểu đường type 1", category: "disease"},
    {id: "type2", name: "Tiểu đường type 2", category: "disease"},
    {id: "underlying_cause", name: "Kiểm soát nguyên nhân nền", category: "management"},
    {id: "urination", name: "Tiểu nhiều", category: "symptom"},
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
    {a: "type2", b: "insulin_resistance", section: "type2"},
    {a: "type2", b: "insulin_deficiency", section: "type2"},
    {a: "type2", b: "obesity", section: "type2"},
    {a: "gestational", b: "pregnancy", section: "gestational"},
    {a: "gestational", b: "insulin_resistance", section: "gestational"},
    {a: "gestational", b: "type2", section: "gestational", context: "later maternal risk"},
    {a: "gestational", b: "heart_disease", section: "gestational", context: "later maternal risk"},
    {a: "monogenic", b: "single_gene_mutation", section: "monogenic"},
    {a: "secondary", b: "hormone_disorder", section: "secondary"},
    {a: "secondary", b: "cushing", section: "secondary"},
    {a: "secondary", b: "acromegaly", section: "secondary"},
    {a: "secondary", b: "pancreatic_disorder", section: "secondary"},
    {a: "secondary", b: "iron_overload", section: "secondary"},
    {a: "secondary", b: "cystic_fibrosis", section: "secondary"},
    {a: "secondary", b: "pcos", section: "secondary"},
    {a: "secondary", b: "steroid", section: "secondary"},
    {a: "type1", b: "autoimmunity", section: "comparison"},
    {a: "type1", b: "genetics", section: "comparison"},
    {a: "type1", b: "environment", section: "comparison"},
    {a: "type1", b: "insulin_deficiency", section: "comparison"}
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
    {a: "gestational", b: "no_symptoms", section: "gestational"},
    {a: "gestational", b: "postpartum_resolution", section: "gestational"},
    {a: "monogenic", b: "early_infant_onset", section: "monogenic", context: "clues for suspicion"},
    {a: "monogenic", b: "atypical_youth", section: "monogenic", context: "clues for suspicion"},
    {a: "monogenic", b: "mild_fasting_hyperglycemia", section: "monogenic", context: "clues for suspicion"},
    {a: "type1", b: "rapid_onset", section: "comparison"},
    {a: "type2", b: "slow_onset", section: "comparison"}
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
    {a: "diabetes", b: "type1", section: "classification"},
    {a: "diabetes", b: "type2", section: "classification"},
    {a: "diabetes", b: "gestational", section: "classification"},
    {a: "diabetes", b: "monogenic", section: "classification"},
    {a: "diabetes", b: "secondary", section: "classification"},
    {a: "monogenic", b: "neonatal", section: "monogenic"},
    {a: "monogenic", b: "mody", section: "monogenic"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:HAS_SUBTYPE {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_3
}
CALL {
  WITH source
  UNWIND [
    {a: "type2", b: "weight_control", section: "type2"},
    {a: "type2", b: "diet", section: "type2"},
    {a: "type2", b: "exercise", section: "type2"},
    {a: "type2", b: "medication_therapy", section: "type2"},
    {a: "gestational", b: "meal_planning", section: "gestational"},
    {a: "gestational", b: "exercise", section: "gestational"},
    {a: "gestational", b: "gestational_weight", section: "gestational"},
    {a: "secondary", b: "underlying_cause", section: "secondary"},
    {a: "secondary", b: "diet", section: "secondary"},
    {a: "secondary", b: "exercise", section: "secondary"},
    {a: "secondary", b: "medication_therapy", section: "secondary"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MANAGED_BY {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_4
}
CALL {
  WITH source
  UNWIND [
    {a: "type2", b: "kidney_damage", section: "type2"},
    {a: "type2", b: "nerve_damage", section: "type2"},
    {a: "type2", b: "retinopathy", section: "type2"},
    {a: "type2", b: "heart_disease", section: "type2"},
    {a: "type2", b: "stroke", section: "type2"},
    {a: "gestational", b: "fetal_overgrowth", section: "gestational"},
    {a: "gestational", b: "newborn_breathing_difficulty", section: "gestational"},
    {a: "gestational", b: "offspring_obesity", section: "gestational"},
    {a: "gestational", b: "offspring_diabetes", section: "gestational"},
    {a: "gestational", b: "cesarean", section: "gestational"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MAY_HAVE_COMPLICATION {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_5
}
CALL {
  WITH source
  UNWIND [
    {a: "gestational", b: "thirst", section: "gestational"},
    {a: "gestational", b: "urination", section: "gestational"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MAY_HAVE_SYMPTOM {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_6
}
CALL {
  WITH source
  UNWIND [
    {a: "gestational", b: "insulin", section: "gestational", context: "if clinically required"},
    {a: "secondary", b: "insulin", section: "secondary"},
    {a: "type1", b: "insulin", section: "comparison"},
    {a: "type2", b: "insulin", section: "comparison", requires_review: true, context: "source simplifies indications; not prescribing guidance"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MEDICATION_MENTIONED {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_7
}
CALL {
  WITH source
  UNWIND [
    {a: "type2", b: "a1c", section: "type2", purpose: "glycemic_control"},
    {a: "gestational", b: "glucose_challenge", section: "gestational"},
    {a: "gestational", b: "ogtt", section: "gestational"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:TEST_MENTIONED {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_8
}
RETURN source.id AS source_id, concept_count,
       rel_count_1 + rel_count_2 + rel_count_3 + rel_count_4 + rel_count_5 + rel_count_6 + rel_count_7 + rel_count_8 AS fact_count;
