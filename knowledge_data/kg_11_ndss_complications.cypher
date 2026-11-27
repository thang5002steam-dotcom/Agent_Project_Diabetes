// Neo4j 5.x / AuraDB. Run the entire file as one statement.
// Selected facts; not a full transcription or clinical decision engine.
// Existing concept properties are preserved; facts are keyed by source_id.
// requires_review=true: verify current guidance and clinical context before use.
MERGE (source:DiabetesSource {id: "ndss_complications_vi_2023"})
SET source += {id: "ndss_complications_vi_2023", title: "Các biến chứng liên quan đến bệnh tiểu đường", publisher: "NDSS (Australia)", url: "https://www.ndss.com.au/wp-content/uploads/fact-sheets/translated/fact-sheet-diabetes-related-complications-vietnamese.pdf", published_date: "2023-04-01", language: "vi", source_type: "pdf", reference: "NDSSFS015V, version 4", page_numbering: "pdf_page_1_based", country: "AU"}
WITH source
CALL {
  WITH source
  UNWIND [
    {id: "atherosclerosis", name: "Xơ vữa động mạch", category: "mechanism"},
    {id: "peripheral_vascular_disease", name: "Bệnh mạch máu ngoại biên", category: "complication"},
    {id: "foot_ulcer", name: "Loét bàn chân", category: "complication"},
    {id: "autonomic_neuropathy", name: "Bệnh thần kinh tự chủ", category: "complication"},
    {id: "gastroparesis", name: "Liệt dạ dày", category: "complication"},
    {id: "diarrhea", name: "Tiêu chảy", category: "condition"},
    {id: "dental_caries", name: "Sâu răng", category: "complication"},
    {id: "gingivitis", name: "Viêm nướu", category: "complication"},
    {id: "periodontal_disease", name: "Bệnh nha chu", category: "complication"},
    {id: "oral_hygiene", name: "Vệ sinh răng miệng", category: "management"},
    {id: "skin_care", name: "Chăm sóc da", category: "management"},
    {id: "facial_droop", name: "Méo mặt một bên", category: "warning_sign"},
    {id: "speech_difficulty", name: "Khó nói", category: "warning_sign"},
    {id: "one_side_weakness", name: "Yếu liệt một bên", category: "warning_sign"},
    {id: "possible_silent_infarction", name: "Nhồi máu cơ tim có thể không triệu chứng", category: "clinical_feature"},
    {id: "smoking", name: "Hút thuốc lá", category: "risk_factor"},
    {id: "blood_test", name: "Xét nghiệm máu", category: "test"},
    {id: "urine_test", name: "Xét nghiệm nước tiểu", category: "test"},
    {id: "diabetes", name: "Đái tháo đường", category: "disease"},
    {id: "macrovascular", name: "Biến chứng mạch máu lớn", category: "complication"},
    {id: "microvascular", name: "Biến chứng vi mạch", category: "complication"},
    {id: "skin_infection", name: "Nhiễm trùng da", category: "symptom"},
    {id: "myocardial_infarction", name: "Nhồi máu cơ tim", category: "complication"},
    {id: "stroke", name: "Đột quỵ", category: "complication"},
    {id: "retinopathy", name: "Bệnh võng mạc", category: "complication"},
    {id: "nephropathy", name: "Bệnh thận", category: "complication"},
    {id: "neuropathy", name: "Bệnh thần kinh", category: "complication"},
    {id: "hyperglycemia", name: "Tăng đường huyết", category: "condition"},
    {id: "hypertension", name: "Tăng huyết áp", category: "risk_factor"},
    {id: "dyslipidemia", name: "Rối loạn lipid máu", category: "risk_factor"},
    {id: "overweight", name: "Thừa cân", category: "risk_factor"},
    {id: "central_obesity", name: "Béo bụng", category: "risk_factor"},
    {id: "family_history", name: "Tiền sử gia đình", category: "risk_factor"},
    {id: "slow_healing", name: "Chậm lành vết thương", category: "symptom"},
    {id: "infection", name: "Nhiễm khuẩn", category: "complication"},
    {id: "amputation", name: "Cắt cụt chi", category: "complication"},
    {id: "chest_pain", name: "Đau ngực", category: "symptom"},
    {id: "dyspnea", name: "Khó thở", category: "warning_sign"},
    {id: "cataract", name: "Đục thủy tinh thể", category: "complication"},
    {id: "glaucoma", name: "Glôcôm", category: "complication"},
    {id: "dry_skin", name: "Da khô", category: "symptom"},
    {id: "peripheral_neuropathy", name: "Bệnh thần kinh ngoại biên", category: "complication"},
    {id: "limb_numbness", name: "Tê hoặc đau chi", category: "symptom"},
    {id: "constipation", name: "Táo bón", category: "condition"},
    {id: "erectile_dysfunction", name: "Rối loạn cương dương", category: "complication"},
    {id: "gum_bleeding", name: "Chảy máu nướu", category: "symptom"},
    {id: "dental_check", name: "Khám răng miệng", category: "management"},
    {id: "eye_check", name: "Khám mắt định kỳ", category: "management"},
    {id: "renal_check", name: "Khám thận định kỳ", category: "management"},
    {id: "glucose_monitoring", name: "Theo dõi đường huyết", category: "management"},
    {id: "bp_control", name: "Kiểm soát huyết áp", category: "management"},
    {id: "lipid_control", name: "Kiểm soát lipid máu", category: "management"},
    {id: "diet", name: "Ăn uống lành mạnh", category: "management"},
    {id: "exercise", name: "Vận động", category: "management"},
    {id: "weight_control", name: "Kiểm soát cân nặng", category: "management"},
    {id: "quit_smoking", name: "Bỏ thuốc lá", category: "management"},
    {id: "follow_up", name: "Tái khám định kỳ", category: "management"}
  ] AS row
  MERGE (n:DiabetesConcept {id: row.id})
  ON CREATE SET n += row
  MERGE (source)-[:MENTIONS]->(n)
  RETURN count(*) AS concept_count
}
CALL {
  WITH source
  UNWIND [
    {a: "macrovascular", b: "hyperglycemia", section: "Mạch máu lớn", requires_review: false, page: 2},
    {a: "macrovascular", b: "hypertension", section: "Mạch máu lớn", requires_review: false, page: 2},
    {a: "macrovascular", b: "dyslipidemia", section: "Mạch máu lớn", requires_review: false, page: 2},
    {a: "macrovascular", b: "overweight", section: "Mạch máu lớn", requires_review: false, page: 2},
    {a: "macrovascular", b: "central_obesity", section: "Mạch máu lớn", requires_review: false, page: 2},
    {a: "macrovascular", b: "smoking", section: "Mạch máu lớn", requires_review: false, page: 2},
    {a: "macrovascular", b: "family_history", section: "Mạch máu lớn", requires_review: false, page: 2},
    {a: "nephropathy", b: "hyperglycemia", section: "Thận", requires_review: false, page: 3},
    {a: "nephropathy", b: "hypertension", section: "Thận", requires_review: false, page: 3}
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
    {a: "myocardial_infarction", b: "possible_silent_infarction", section: "Tim", requires_review: false, context: "Có thể không biểu hiện triệu chứng ở một số người bệnh", page: 2}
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
    {a: "macrovascular", b: "atherosclerosis", section: "Mạch máu lớn", requires_review: false, page: 1}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:HAS_MECHANISM {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_3
}
CALL {
  WITH source
  UNWIND [
    {a: "macrovascular", b: "myocardial_infarction", section: "Mạch máu lớn", requires_review: false, page: 1},
    {a: "macrovascular", b: "stroke", section: "Mạch máu lớn", requires_review: false, page: 1},
    {a: "macrovascular", b: "peripheral_vascular_disease", section: "Mạch máu lớn", requires_review: false, page: 1},
    {a: "microvascular", b: "retinopathy", section: "Mạch máu nhỏ", requires_review: false, page: 2},
    {a: "microvascular", b: "nephropathy", section: "Mạch máu nhỏ", requires_review: false, page: 2},
    {a: "microvascular", b: "neuropathy", section: "Mạch máu nhỏ", requires_review: false, page: 2}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:HAS_MEMBER {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_4
}
CALL {
  WITH source
  UNWIND [
    {a: "stroke", b: "facial_droop", section: "Não bộ", requires_review: false, page: 2},
    {a: "stroke", b: "speech_difficulty", section: "Não bộ", requires_review: false, page: 2},
    {a: "stroke", b: "one_side_weakness", section: "Não bộ", requires_review: false, page: 2}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:HAS_WARNING_SIGN {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_5
}
CALL {
  WITH source
  UNWIND [
    {a: "diabetes", b: "oral_hygiene", section: "Răng và da", requires_review: false, page: 3},
    {a: "diabetes", b: "dental_check", section: "Răng và da", requires_review: false, page: 3},
    {a: "diabetes", b: "skin_care", section: "Răng và da", requires_review: false, page: 3},
    {a: "diabetes", b: "eye_check", section: "Mắt", requires_review: true, interval_months_max: 24, context: "Khuyến cáo NDSS 2023; lịch cá nhân có thể khác", page: 3},
    {a: "diabetes", b: "renal_check", section: "Thận", requires_review: true, interval_months_max: 12, page: 3},
    {a: "diabetes", b: "glucose_monitoring", section: "Duy trì sức khỏe", requires_review: false, page: 4},
    {a: "diabetes", b: "bp_control", section: "Duy trì sức khỏe", requires_review: false, page: 4},
    {a: "diabetes", b: "lipid_control", section: "Duy trì sức khỏe", requires_review: false, page: 4},
    {a: "diabetes", b: "diet", section: "Duy trì sức khỏe", requires_review: false, page: 4},
    {a: "diabetes", b: "exercise", section: "Duy trì sức khỏe", requires_review: false, page: 4},
    {a: "diabetes", b: "weight_control", section: "Duy trì sức khỏe", requires_review: false, page: 4},
    {a: "diabetes", b: "quit_smoking", section: "Duy trì sức khỏe", requires_review: false, page: 4},
    {a: "diabetes", b: "follow_up", section: "Duy trì sức khỏe", requires_review: false, page: 4}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MANAGED_BY {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_6
}
CALL {
  WITH source
  UNWIND [
    {a: "diabetes", b: "macrovascular", section: "Biến chứng thường gặp", requires_review: false, page: 1},
    {a: "diabetes", b: "microvascular", section: "Biến chứng thường gặp", requires_review: false, page: 1},
    {a: "diabetes", b: "dental_caries", section: "Răng và da", requires_review: false, page: 3},
    {a: "diabetes", b: "gingivitis", section: "Răng và da", requires_review: false, page: 3},
    {a: "diabetes", b: "periodontal_disease", section: "Răng và da", requires_review: false, page: 3},
    {a: "diabetes", b: "skin_infection", section: "Răng và da", requires_review: false, page: 3},
    {a: "peripheral_vascular_disease", b: "foot_ulcer", section: "Chi dưới", requires_review: false, page: 2},
    {a: "peripheral_vascular_disease", b: "infection", section: "Chi dưới", requires_review: false, page: 2},
    {a: "peripheral_vascular_disease", b: "amputation", section: "Chi dưới", requires_review: false, page: 2},
    {a: "diabetes", b: "cataract", section: "Mắt, da, thần kinh", requires_review: false, page: 3},
    {a: "diabetes", b: "glaucoma", section: "Mắt, da, thần kinh", requires_review: false, page: 3},
    {a: "diabetes", b: "dry_skin", section: "Mắt, da, thần kinh", requires_review: false, page: 3},
    {a: "diabetes", b: "peripheral_neuropathy", section: "Mắt, da, thần kinh", requires_review: false, page: 3},
    {a: "diabetes", b: "autonomic_neuropathy", section: "Mắt, da, thần kinh", requires_review: false, page: 3},
    {a: "autonomic_neuropathy", b: "gastroparesis", section: "Thần kinh", requires_review: false, page: 3},
    {a: "autonomic_neuropathy", b: "diarrhea", section: "Thần kinh", requires_review: false, page: 3},
    {a: "autonomic_neuropathy", b: "constipation", section: "Thần kinh", requires_review: false, page: 3},
    {a: "autonomic_neuropathy", b: "erectile_dysfunction", section: "Thần kinh", requires_review: false, page: 3}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MAY_HAVE_COMPLICATION {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_7
}
CALL {
  WITH source
  UNWIND [
    {a: "peripheral_vascular_disease", b: "slow_healing", section: "Chi dưới", requires_review: false, page: 2},
    {a: "myocardial_infarction", b: "chest_pain", section: "Tim", requires_review: false, page: 2},
    {a: "myocardial_infarction", b: "dyspnea", section: "Tim", requires_review: false, page: 2},
    {a: "peripheral_neuropathy", b: "limb_numbness", section: "Thần kinh", requires_review: false, page: 3},
    {a: "gingivitis", b: "gum_bleeding", section: "Răng và nướu", requires_review: false, page: 3}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MAY_HAVE_SYMPTOM {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_8
}
CALL {
  WITH source
  UNWIND [
    {a: "renal_check", b: "blood_test", section: "Thận", requires_review: false, page: 3},
    {a: "renal_check", b: "urine_test", section: "Thận", requires_review: false, page: 3}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:TEST_MENTIONED {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_9
}
RETURN source.id AS source_id, concept_count, rel_count_1 + rel_count_2 + rel_count_3 + rel_count_4 + rel_count_5 + rel_count_6 + rel_count_7 + rel_count_8 + rel_count_9 AS fact_count;
