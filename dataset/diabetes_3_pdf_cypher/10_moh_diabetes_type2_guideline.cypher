// Neo4j 5.x / AuraDB. Run the entire file as one statement.
// Selected facts; not a full transcription or clinical decision engine.
// Existing concept properties are preserved; facts are keyed by source_id.
// requires_review=true: verify current guidance and clinical context before use.
MERGE (source:DiabetesSource {id: "moh_5481_2020"})
SET source += {id: "moh_5481_2020", title: "Hướng dẫn chẩn đoán và điều trị đái tháo đường típ 2", publisher: "Bộ Y tế Việt Nam", url: "https://daithaoduong.com/wp-content/uploads/Phac-do-Bo-Y-Te-dieu-tri-dai-thao-duong-type-2.pdf", published_date: "2020-12-30", language: "vi", source_type: "pdf", reference: "5481/QĐ-BYT", page_numbering: "printed_page", requires_review: true, review_note: "Bản 2020; chưa tích hợp sửa đổi 1353/QĐ-BYT năm 2021"}
WITH source
CALL {
  WITH source
  UNWIND [
    {id: "metabolic_disorder", name: "Rối loạn chuyển hóa", category: "mechanism"},
    {id: "macrovascular", name: "Biến chứng mạch máu lớn", category: "complication"},
    {id: "microvascular", name: "Biến chứng vi mạch", category: "complication"},
    {id: "heart_failure", name: "Suy tim", category: "complication"},
    {id: "chronic_kidney_disease", name: "Bệnh thận mạn", category: "complication"},
    {id: "cataract", name: "Đục thủy tinh thể", category: "complication"},
    {id: "glaucoma", name: "Glôcôm", category: "complication"},
    {id: "uacr", name: "Tỷ số albumin/creatinin niệu (UACR)", category: "test"},
    {id: "egfr", name: "Mức lọc cầu thận ước tính (eGFR)", category: "test"},
    {id: "ketone_acidosis", name: "Nhiễm toan ceton", category: "complication"},
    {id: "lactic_acidosis", name: "Nhiễm toan lactic", category: "complication"},
    {id: "hyperosmolar_state", name: "Tăng áp lực thẩm thấu", category: "complication"},
    {id: "renal_check", name: "Khám thận định kỳ", category: "management"},
    {id: "dental_check", name: "Khám răng miệng", category: "management"},
    {id: "moh_adult_a1c_target", name: "Mục tiêu HbA1c người lớn không mang thai (BYT 2020)", category: "measurement"},
    {id: "moh_adult_premeal_target", name: "Mục tiêu đường huyết trước ăn (BYT 2020)", category: "measurement"},
    {id: "moh_adult_postmeal_target", name: "Mục tiêu đường huyết sau ăn (BYT 2020)", category: "measurement"},
    {id: "moh_hypo_level1", name: "Hạ đường huyết mức 1 (BYT 2020)", category: "measurement"},
    {id: "moh_hypo_level2", name: "Hạ đường huyết mức 2 (BYT 2020)", category: "measurement"},
    {id: "moh_hypo_level3", name: "Hạ đường huyết mức 3 (BYT 2020)", category: "clinical_feature"},
    {id: "diabetes", name: "Đái tháo đường", category: "disease"},
    {id: "hyperglycemia", name: "Tăng đường huyết", category: "condition"},
    {id: "type1", name: "Tiểu đường type 1", category: "disease"},
    {id: "type2", name: "Tiểu đường type 2", category: "disease"},
    {id: "gestational", name: "Tiểu đường thai kỳ", category: "disease"},
    {id: "secondary", name: "Tiểu đường thứ phát", category: "disease"},
    {id: "beta_cell_destruction", name: "Phá hủy tế bào beta tụy", category: "mechanism"},
    {id: "insulin_deficiency", name: "Thiếu insulin", category: "mechanism"},
    {id: "beta_cell_decline", name: "Suy giảm chức năng tế bào beta", category: "mechanism"},
    {id: "insulin_resistance", name: "Đề kháng insulin", category: "mechanism"},
    {id: "heart_damage", name: "Tổn thương tim", category: "complication"},
    {id: "kidney_damage", name: "Tổn thương thận", category: "complication"},
    {id: "nerve_damage", name: "Tổn thương thần kinh", category: "complication"},
    {id: "retinopathy", name: "Bệnh võng mạc", category: "complication"},
    {id: "fpg", name: "Glucose huyết tương lúc đói (FPG)", category: "test"},
    {id: "ogtt", name: "Nghiệm pháp dung nạp glucose đường uống (OGTT)", category: "test"},
    {id: "a1c", name: "A1c", category: "test"},
    {id: "rpg", name: "Đường huyết huyết tương ngẫu nhiên (RPG)", category: "test"},
    {id: "prediabetes", name: "Tiền tiểu đường", category: "condition"},
    {id: "overweight", name: "Thừa cân", category: "risk_factor"},
    {id: "obesity", name: "Béo phì", category: "risk_factor"},
    {id: "family_history", name: "Tiền sử gia đình", category: "risk_factor"},
    {id: "inactivity", name: "Ít vận động", category: "risk_factor"},
    {id: "hypertension", name: "Tăng huyết áp", category: "risk_factor"},
    {id: "pcos", name: "Hội chứng buồng trứng đa nang", category: "disease"},
    {id: "dyslipidemia", name: "Rối loạn lipid máu", category: "risk_factor"},
    {id: "screening", name: "Tầm soát đái tháo đường", category: "management"},
    {id: "diet", name: "Ăn uống lành mạnh", category: "management"},
    {id: "exercise", name: "Vận động", category: "management"},
    {id: "weight_control", name: "Kiểm soát cân nặng", category: "management"},
    {id: "bp_control", name: "Kiểm soát huyết áp", category: "management"},
    {id: "lipid_control", name: "Kiểm soát lipid máu", category: "management"},
    {id: "medication_adherence", name: "Tuân thủ đơn thuốc", category: "management"},
    {id: "quit_smoking", name: "Bỏ thuốc lá", category: "management"},
    {id: "metformin", name: "Metformin", category: "medication"},
    {id: "sulfonylureas", name: "Sulfonylurea", category: "drug_class"},
    {id: "alpha_glucosidase_inhibitor", name: "Ức chế alpha-glucosidase", category: "drug_class"},
    {id: "sglt2_inhibitor", name: "Ức chế SGLT2", category: "drug_class"},
    {id: "dpp4_inhibitor", name: "Ức chế DPP-4", category: "drug_class"},
    {id: "thiazolidinediones", name: "Thiazolidinedione", category: "drug_class"},
    {id: "glp1_agonist", name: "Đồng vận GLP-1", category: "drug_class"},
    {id: "insulin", name: "Insulin", category: "hormone"},
    {id: "atherosclerotic_cvd", name: "Bệnh tim mạch do xơ vữa", category: "risk_factor"},
    {id: "follow_up", name: "Tái khám định kỳ", category: "management"},
    {id: "nephropathy", name: "Bệnh thận", category: "complication"},
    {id: "neuropathy", name: "Bệnh thần kinh", category: "complication"},
    {id: "coronary_disease", name: "Bệnh động mạch vành", category: "complication"},
    {id: "myocardial_infarction", name: "Nhồi máu cơ tim", category: "complication"},
    {id: "eye_check", name: "Khám mắt định kỳ", category: "management"},
    {id: "hypoglycemia", name: "Hạ đường huyết", category: "condition"},
    {id: "glucose_monitoring", name: "Theo dõi đường huyết", category: "management"}
  ] AS row
  MERGE (n:DiabetesConcept {id: row.id})
  ON CREATE SET n += row
  MERGE (source)-[:MENTIONS]->(n)
  RETURN count(*) AS concept_count
}
CALL {
  WITH source
  UNWIND [
    {a: "type2", b: "overweight", section: "Phần 2.1.2", requires_review: true, context: "Yếu tố tầm soát ở người lớn; xem điều kiện trong nguồn", page: 9},
    {a: "type2", b: "obesity", section: "Phần 2.1.2", requires_review: true, context: "Yếu tố tầm soát ở người lớn; xem điều kiện trong nguồn", page: 9},
    {a: "type2", b: "family_history", section: "Phần 2.1.2", requires_review: true, context: "Yếu tố tầm soát ở người lớn; xem điều kiện trong nguồn", page: 9},
    {a: "type2", b: "inactivity", section: "Phần 2.1.2", requires_review: true, context: "Yếu tố tầm soát ở người lớn; xem điều kiện trong nguồn", page: 9},
    {a: "type2", b: "hypertension", section: "Phần 2.1.2", requires_review: true, context: "Yếu tố tầm soát ở người lớn; xem điều kiện trong nguồn", page: 9},
    {a: "type2", b: "pcos", section: "Phần 2.1.2", requires_review: true, context: "Yếu tố tầm soát ở người lớn; xem điều kiện trong nguồn", page: 9},
    {a: "type2", b: "dyslipidemia", section: "Phần 2.1.2", requires_review: true, context: "Yếu tố tầm soát ở người lớn; xem điều kiện trong nguồn", page: 9},
    {a: "type2", b: "heart_failure", section: "Phần 4.4.2", requires_review: true, context: "Bệnh đồng mắc ảnh hưởng lựa chọn điều trị", page: 23},
    {a: "type2", b: "chronic_kidney_disease", section: "Phần 4.4.2", requires_review: true, context: "Bệnh đồng mắc ảnh hưởng lựa chọn điều trị", page: 23},
    {a: "type2", b: "atherosclerotic_cvd", section: "Phần 4.4.2", requires_review: true, context: "Bệnh đồng mắc ảnh hưởng lựa chọn điều trị", page: 23},
    {a: "hypoglycemia", b: "insulin", section: "Phần 4.4.2", requires_review: true, page: 23},
    {a: "hypoglycemia", b: "sulfonylureas", section: "Phần 4.4.2", requires_review: true, page: 23}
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
    {a: "diabetes", b: "metabolic_disorder", section: "Phần 1", requires_review: false, page: 8},
    {a: "diabetes", b: "hyperglycemia", section: "Phần 1", requires_review: false, page: 8},
    {a: "hypoglycemia", b: "moh_hypo_level3", section: "Phần 6.2", requires_review: true, context: "Nặng, cần xử trí cấp cứu", page: 40}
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
    {a: "type1", b: "beta_cell_destruction", section: "Phần 2.2.1", requires_review: false, page: 11},
    {a: "type1", b: "insulin_deficiency", section: "Phần 2.2.1", requires_review: false, page: 11},
    {a: "type2", b: "beta_cell_decline", section: "Phần 2.2.2", requires_review: false, page: 12},
    {a: "type2", b: "insulin_resistance", section: "Phần 2.2.2", requires_review: false, page: 12}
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
    {a: "microvascular", b: "retinopathy", section: "Phần 8.1", requires_review: false, page: 48},
    {a: "microvascular", b: "nephropathy", section: "Phần 8.1", requires_review: false, page: 48},
    {a: "microvascular", b: "neuropathy", section: "Phần 8.1", requires_review: false, page: 48},
    {a: "macrovascular", b: "coronary_disease", section: "Phần 8.2", requires_review: false, page: 50},
    {a: "macrovascular", b: "myocardial_infarction", section: "Phần 8.2", requires_review: false, page: 50}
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
    {a: "type2", b: "moh_adult_a1c_target", section: "Phần 4.2, Bảng 4", requires_review: true, criterion_type: "treatment_target", population: "Người trưởng thành không mang thai; cá thể hóa", max_value: 7, unit: "%", max_inclusive: false, page: 19},
    {a: "type2", b: "moh_adult_premeal_target", section: "Phần 4.2, Bảng 4", requires_review: true, criterion_type: "treatment_target", population: "Người trưởng thành không mang thai; cá thể hóa", min_value: 80, max_value: 130, unit: "mg/dL", timing: "premeal", page: 19},
    {a: "type2", b: "moh_adult_postmeal_target", section: "Phần 4.2, Bảng 4", requires_review: true, criterion_type: "treatment_target", population: "Người trưởng thành không mang thai; cá thể hóa", max_value: 180, unit: "mg/dL", max_inclusive: false, timing: "1–2 giờ từ khi ăn", page: 19},
    {a: "hypoglycemia", b: "moh_hypo_level1", section: "Phần 6.2", requires_review: true, min_value: 54, max_value: 70, max_inclusive: false, unit: "mg/dL", page: 40},
    {a: "hypoglycemia", b: "moh_hypo_level2", section: "Phần 6.2", requires_review: true, max_value: 54, max_inclusive: false, unit: "mg/dL", page: 40}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:HAS_REPORTED_RANGE {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_5
}
CALL {
  WITH source
  UNWIND [
    {a: "diabetes", b: "type1", section: "Phần 2.2", requires_review: false, page: 11},
    {a: "diabetes", b: "type2", section: "Phần 2.2", requires_review: false, page: 11},
    {a: "diabetes", b: "gestational", section: "Phần 2.2", requires_review: false, page: 11},
    {a: "diabetes", b: "secondary", section: "Phần 2.2", requires_review: false, page: 11}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:HAS_SUBTYPE {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_6
}
CALL {
  WITH source
  UNWIND [
    {a: "diabetes", b: "screening", section: "Phần 2.1.2", requires_review: true, context: "Tầm soát theo tuổi và yếu tố nguy cơ; tiêu chí bản 2020", page: 9},
    {a: "type2", b: "diet", section: "Phần 4.1", requires_review: true, page: 18},
    {a: "type2", b: "exercise", section: "Phần 4.1", requires_review: true, page: 18},
    {a: "type2", b: "weight_control", section: "Phần 4.1", requires_review: true, page: 18},
    {a: "type2", b: "bp_control", section: "Phần 4.1", requires_review: true, page: 18},
    {a: "type2", b: "lipid_control", section: "Phần 4.1", requires_review: true, page: 18},
    {a: "type2", b: "medication_adherence", section: "Phần 4.1", requires_review: true, page: 18},
    {a: "type2", b: "quit_smoking", section: "Phần 4.1", requires_review: true, page: 18},
    {a: "type2", b: "follow_up", section: "Phần 4.4.2", requires_review: true, interval_months: 3, context: "Đánh giá lại chiến lược điều trị", page: 23},
    {a: "type2", b: "eye_check", section: "Phần 8.1.1", requires_review: true, context: "Khám mắt khi chẩn đoán; lịch tiếp theo tùy kết quả", page: 48},
    {a: "type2", b: "renal_check", section: "Phần 8.1", requires_review: true, context: "Tầm soát từ lúc chẩn đoán", page: 49},
    {a: "diabetes", b: "dental_check", section: "Phần 4.9", requires_review: true, interval_months: 12},
    {a: "diabetes", b: "glucose_monitoring", section: "Phần 10", requires_review: true, context: "Tần suất phụ thuộc điều trị và tình trạng bệnh"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MANAGED_BY {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_7
}
CALL {
  WITH source
  UNWIND [
    {a: "diabetes", b: "heart_damage", section: "Phần 1", requires_review: false, page: 8},
    {a: "diabetes", b: "kidney_damage", section: "Phần 1", requires_review: false, page: 8},
    {a: "diabetes", b: "nerve_damage", section: "Phần 1", requires_review: false, page: 8},
    {a: "diabetes", b: "retinopathy", section: "Phần 1", requires_review: false, page: 8},
    {a: "diabetes", b: "ketone_acidosis", section: "Phần 7", requires_review: true},
    {a: "diabetes", b: "lactic_acidosis", section: "Phần 7", requires_review: true},
    {a: "diabetes", b: "hyperosmolar_state", section: "Phần 7", requires_review: true},
    {a: "diabetes", b: "microvascular", section: "Phần 8", requires_review: false, page: 48},
    {a: "diabetes", b: "macrovascular", section: "Phần 8", requires_review: false, page: 48},
    {a: "diabetes", b: "cataract", section: "Phần 8.1.1", requires_review: false, page: 48},
    {a: "diabetes", b: "glaucoma", section: "Phần 8.1.1", requires_review: false, page: 48}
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
    {a: "type2", b: "metformin", section: "Phần 4.1", requires_review: true, context: "Nhóm thuốc trong hướng dẫn 2020; không phải đơn thuốc", page: 18},
    {a: "type2", b: "sulfonylureas", section: "Phần 4.1", requires_review: true, context: "Nhóm thuốc trong hướng dẫn 2020; không phải đơn thuốc", page: 18},
    {a: "type2", b: "alpha_glucosidase_inhibitor", section: "Phần 4.1", requires_review: true, context: "Nhóm thuốc trong hướng dẫn 2020; không phải đơn thuốc", page: 18},
    {a: "type2", b: "sglt2_inhibitor", section: "Phần 4.1", requires_review: true, context: "Nhóm thuốc trong hướng dẫn 2020; không phải đơn thuốc", page: 18},
    {a: "type2", b: "dpp4_inhibitor", section: "Phần 4.1", requires_review: true, context: "Nhóm thuốc trong hướng dẫn 2020; không phải đơn thuốc", page: 18},
    {a: "type2", b: "thiazolidinediones", section: "Phần 4.1", requires_review: true, context: "Nhóm thuốc trong hướng dẫn 2020; không phải đơn thuốc", page: 18},
    {a: "type2", b: "glp1_agonist", section: "Phần 4.1", requires_review: true, context: "Nhóm thuốc trong hướng dẫn 2020; không phải đơn thuốc", page: 18},
    {a: "type2", b: "insulin", section: "Phần 4.1", requires_review: true, context: "Nhóm thuốc trong hướng dẫn 2020; không phải đơn thuốc", page: 18}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MEDICATION_MENTIONED {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_9
}
CALL {
  WITH source
  UNWIND [
    {a: "diabetes", b: "fpg", section: "Phần 2.1.1", requires_review: true, min_value: 126, unit: "mg/dL", min_inclusive: true, criterion_type: "diagnostic", confirmation_count: 2, fasting_hours_min: 8, page: 9},
    {a: "diabetes", b: "ogtt", section: "Phần 2.1.1", requires_review: true, min_value: 200, unit: "mg/dL", min_inclusive: true, criterion_type: "diagnostic", confirmation_count: 2, glucose_load_g: 75, post_load_hours: 2, page: 9},
    {a: "diabetes", b: "a1c", section: "Phần 2.1.1", requires_review: true, min_value: 6.5, unit: "%", min_inclusive: true, criterion_type: "diagnostic", confirmation_count: 2, context: "Xét nghiệm chuẩn hóa", page: 9},
    {a: "diabetes", b: "rpg", section: "Phần 2.1.1", requires_review: true, min_value: 200, unit: "mg/dL", min_inclusive: true, criterion_type: "diagnostic", confirmation_count: 1, context: "Có triệu chứng tăng đường huyết điển hình hoặc cơn tăng đường huyết cấp", page: 9},
    {a: "prediabetes", b: "fpg", section: "Phần 2, Hình 1", requires_review: true, min_value: 100, max_value: 125, unit: "mg/dL", criterion_type: "prediabetes", fasting_hours_min: 8, page: 11},
    {a: "prediabetes", b: "ogtt", section: "Phần 2, Hình 1", requires_review: true, min_value: 140, max_value: 199, unit: "mg/dL", criterion_type: "prediabetes", glucose_load_g: 75, post_load_hours: 2, page: 11},
    {a: "prediabetes", b: "a1c", section: "Phần 2, Hình 1", requires_review: true, min_value: 5.7, max_value: 6.4, unit: "%", criterion_type: "prediabetes", page: 11},
    {a: "renal_check", b: "uacr", section: "Phần 8.1", requires_review: true, page: 49},
    {a: "renal_check", b: "egfr", section: "Phần 8.1", requires_review: true, page: 49}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:TEST_MENTIONED {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_10
}
RETURN source.id AS source_id, concept_count, rel_count_1 + rel_count_2 + rel_count_3 + rel_count_4 + rel_count_5 + rel_count_6 + rel_count_7 + rel_count_8 + rel_count_9 + rel_count_10 AS fact_count;
