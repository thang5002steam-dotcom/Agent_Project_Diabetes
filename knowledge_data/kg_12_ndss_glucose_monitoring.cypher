// Neo4j 5.x / AuraDB. Run the entire file as one statement.
// Selected facts; not a full transcription or clinical decision engine.
// Existing concept properties are preserved; facts are keyed by source_id.
// requires_review=true: verify current guidance and clinical context before use.
MERGE (source:DiabetesSource {id: "ndss_glucose_monitoring_vi_2023"})
SET source += {id: "ndss_glucose_monitoring_vi_2023", title: "Theo dõi đường huyết", publisher: "NDSS (Australia)", url: "https://www.ndss.com.au/wp-content/uploads/fact-sheets/translated/fact-sheet-blood-glucose-monitoring-vietnamese.pdf", published_date: "2023-02-01", language: "vi", source_type: "pdf", reference: "NDSSFS004V, version 4", page_numbering: "pdf_page_1_based", country: "AU"}
WITH source
CALL {
  WITH source
  UNWIND [
    {id: "glucose_meter", name: "Máy đo đường huyết", category: "device"},
    {id: "lancet", name: "Kim chích lấy máu", category: "device"},
    {id: "glucose_test_strip", name: "Que thử đường huyết", category: "device"},
    {id: "cgm", name: "Máy theo dõi glucose liên tục (CGM)", category: "device"},
    {id: "flash_gm", name: "Thiết bị theo dõi glucose Flash", category: "device"},
    {id: "ketone_test", name: "Xét nghiệm ceton", category: "test"},
    {id: "stress", name: "Căng thẳng", category: "risk_factor"},
    {id: "illness", name: "Bệnh cấp hoặc đau ốm", category: "condition"},
    {id: "alcohol", name: "Rượu bia", category: "risk_factor"},
    {id: "premeal_monitoring", name: "Đo trước bữa ăn", category: "management"},
    {id: "postmeal_monitoring", name: "Đo sau bữa ăn", category: "management"},
    {id: "bedtime_monitoring", name: "Đo trước khi ngủ", category: "management"},
    {id: "pre_drive_exercise_monitoring", name: "Đo trước lái xe hoặc vận động", category: "management"},
    {id: "ndss_premeal_target", name: "Mục tiêu trước ăn (NDSS 2023)", category: "measurement"},
    {id: "ndss_postmeal_target", name: "Mục tiêu sau ăn (NDSS 2023)", category: "measurement"},
    {id: "ndss_a1c_target", name: "Mục tiêu HbA1c (NDSS 2023)", category: "measurement"},
    {id: "ndss_hypoglycemia_threshold", name: "Ngưỡng hạ đường huyết (NDSS 2023)", category: "measurement"},
    {id: "meter_hand_hygiene", name: "Rửa và lau khô tay", category: "management"},
    {id: "meter_strip_check", name: "Kiểm tra que thử và mẫu máu", category: "management"},
    {id: "meter_device_check", name: "Kiểm tra máy, nhiệt độ và pin", category: "management"},
    {id: "diabetes", name: "Đái tháo đường", category: "disease"},
    {id: "glucose_monitoring", name: "Theo dõi đường huyết", category: "management"},
    {id: "diet", name: "Ăn uống lành mạnh", category: "management"},
    {id: "exercise", name: "Vận động", category: "management"},
    {id: "follow_up", name: "Tái khám định kỳ", category: "management"},
    {id: "medication_therapy", name: "Điều trị bằng thuốc", category: "management"},
    {id: "hypoglycemia", name: "Hạ đường huyết", category: "condition"},
    {id: "hyperglycemia", name: "Tăng đường huyết", category: "condition"},
    {id: "type1", name: "Tiểu đường type 1", category: "disease"},
    {id: "type2", name: "Tiểu đường type 2", category: "disease"},
    {id: "pregnancy", name: "Mang thai", category: "risk_factor"},
    {id: "steroid", name: "Steroid", category: "medication"},
    {id: "glucose", name: "Glucose", category: "substance"},
    {id: "carbohydrate", name: "Carbohydrate", category: "nutrition"},
    {id: "insulin", name: "Insulin", category: "hormone"},
    {id: "consult_doctor", name: "Tham khảo bác sĩ", category: "management"},
    {id: "a1c", name: "A1c", category: "test"}
  ] AS row
  MERGE (n:DiabetesConcept {id: row.id})
  ON CREATE SET n += row
  MERGE (source)-[:MENTIONS]->(n)
  RETURN count(*) AS concept_count
}
CALL {
  WITH source
  UNWIND [
    {a: "glucose_monitoring", b: "hypoglycemia", section: "Lợi ích theo dõi", requires_review: false, page: 1},
    {a: "glucose_monitoring", b: "hyperglycemia", section: "Lợi ích theo dõi", requires_review: false, page: 1},
    {a: "glucose_monitoring", b: "medication_therapy", section: "Lợi ích theo dõi", requires_review: false, page: 1},
    {a: "glucose_monitoring", b: "stress", section: "Khi có thể cần đo nhiều hơn", requires_review: true, context: "Tần suất do chuyên gia xác định", page: 2},
    {a: "glucose_monitoring", b: "illness", section: "Khi có thể cần đo nhiều hơn", requires_review: true, context: "Tần suất do chuyên gia xác định", page: 2},
    {a: "glucose_monitoring", b: "pregnancy", section: "Khi có thể cần đo nhiều hơn", requires_review: true, context: "Tần suất do chuyên gia xác định", page: 2},
    {a: "glucose_monitoring", b: "steroid", section: "Khi có thể cần đo nhiều hơn", requires_review: true, context: "Tần suất do chuyên gia xác định", page: 2},
    {a: "glucose", b: "carbohydrate", section: "Yếu tố dao động đường huyết", requires_review: false, page: 3},
    {a: "glucose", b: "exercise", section: "Yếu tố dao động đường huyết", requires_review: false, page: 3},
    {a: "glucose", b: "medication_therapy", section: "Yếu tố dao động đường huyết", requires_review: false, page: 3},
    {a: "glucose", b: "stress", section: "Yếu tố dao động đường huyết", requires_review: false, page: 3},
    {a: "glucose", b: "illness", section: "Yếu tố dao động đường huyết", requires_review: false, page: 3},
    {a: "glucose", b: "alcohol", section: "Yếu tố dao động đường huyết", requires_review: false, page: 3},
    {a: "glucose", b: "steroid", section: "Yếu tố dao động đường huyết", requires_review: false, page: 3},
    {a: "hypoglycemia", b: "insulin", section: "Nguy cơ hạ đường huyết", requires_review: true, context: "Insulin và một số thuốc hạ đường huyết", page: 3}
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
    {a: "glucose_monitoring", b: "glucose_meter", section: "Cách theo dõi", requires_review: false, page: 2},
    {a: "glucose_monitoring", b: "lancet", section: "Cách theo dõi", requires_review: false, page: 2},
    {a: "glucose_monitoring", b: "glucose_test_strip", section: "Cách theo dõi", requires_review: false, page: 2},
    {a: "glucose_monitoring", b: "cgm", section: "Cách theo dõi", requires_review: false, page: 2},
    {a: "glucose_monitoring", b: "flash_gm", section: "Cách theo dõi", requires_review: false, page: 2}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:DELIVERED_WITH {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_2
}
CALL {
  WITH source
  UNWIND [
    {a: "postmeal_monitoring", b: "ndss_postmeal_target", section: "Mục tiêu", requires_review: true, context: "Không dùng làm tiêu chuẩn chẩn đoán", page: 2}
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
    {a: "glucose_monitoring", b: "premeal_monitoring", section: "Thời điểm kiểm tra", requires_review: false, page: 2},
    {a: "glucose_monitoring", b: "postmeal_monitoring", section: "Thời điểm kiểm tra", requires_review: false, page: 2},
    {a: "glucose_monitoring", b: "bedtime_monitoring", section: "Thời điểm kiểm tra", requires_review: false, page: 2},
    {a: "glucose_monitoring", b: "pre_drive_exercise_monitoring", section: "Thời điểm kiểm tra", requires_review: false, page: 2}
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
    {a: "type1", b: "ndss_premeal_target", section: "Mục tiêu", requires_review: true, min_value: 4, max_value: 7, unit: "mmol/L", timing: "Nhịn ăn hoặc trước bữa ăn", criterion_type: "treatment_target", context: "Mức tham khảo NDSS; cá thể hóa", page: 2},
    {a: "type1", b: "ndss_postmeal_target", section: "Mục tiêu", requires_review: true, min_value: 5, max_value: 10, unit: "mmol/L", timing: "2 giờ từ khi bắt đầu ăn", criterion_type: "treatment_target", context: "Mức tham khảo NDSS; cá thể hóa", page: 2},
    {a: "type2", b: "ndss_premeal_target", section: "Mục tiêu", requires_review: true, min_value: 4, max_value: 7, unit: "mmol/L", timing: "Nhịn ăn hoặc trước bữa ăn", criterion_type: "treatment_target", context: "Mức tham khảo NDSS; cá thể hóa", page: 2},
    {a: "type2", b: "ndss_postmeal_target", section: "Mục tiêu", requires_review: true, min_value: 5, max_value: 10, unit: "mmol/L", timing: "2 giờ từ khi bắt đầu ăn", criterion_type: "treatment_target", context: "Mức tham khảo NDSS; cá thể hóa", page: 2},
    {a: "hypoglycemia", b: "ndss_hypoglycemia_threshold", section: "Nguy cơ hạ đường huyết", requires_review: true, max_value: 4, max_inclusive: false, unit: "mmol/L", criterion_type: "hypoglycemia_threshold", page: 3},
    {a: "a1c", b: "ndss_a1c_target", section: "HbA1c", requires_review: true, max_value: 7, max_inclusive: true, unit: "%", criterion_type: "treatment_target", context: "Mục tiêu tham khảo cho đa số; cá thể hóa", page: 4}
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
    {a: "diabetes", b: "glucose_monitoring", section: "Theo dõi và quản lý", requires_review: false, page: 1},
    {a: "diabetes", b: "diet", section: "Theo dõi và quản lý", requires_review: false, page: 1},
    {a: "diabetes", b: "exercise", section: "Theo dõi và quản lý", requires_review: false, page: 1},
    {a: "diabetes", b: "follow_up", section: "Theo dõi và quản lý", requires_review: false, page: 1},
    {a: "diabetes", b: "medication_therapy", section: "Theo dõi và quản lý", requires_review: false, page: 1},
    {a: "glucose_meter", b: "meter_hand_hygiene", section: "Số đo bất thường", requires_review: false, page: 4},
    {a: "glucose_meter", b: "meter_strip_check", section: "Số đo bất thường", requires_review: false, page: 4},
    {a: "glucose_meter", b: "meter_device_check", section: "Số đo bất thường", requires_review: false, page: 4}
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
    {a: "hyperglycemia", b: "consult_doctor", section: "Đường huyết cao", requires_review: true, context: "Đường huyết thường xuyên trên mục tiêu", page: 3}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:REQUIRES_ACTION {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_7
}
CALL {
  WITH source
  UNWIND [
    {a: "type1", b: "ketone_test", section: "Đường huyết cao", requires_review: true, context: "Khi đường huyết cao hoặc đau ốm; nếu có ceton hoặc không khỏe, tìm chăm sóc y tế", page: 3},
    {a: "diabetes", b: "a1c", section: "HbA1c", requires_review: true, lookback_weeks_min: 10, lookback_weeks_max: 12, page: 4}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:TEST_MENTIONED {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_8
}
RETURN source.id AS source_id, concept_count, rel_count_1 + rel_count_2 + rel_count_3 + rel_count_4 + rel_count_5 + rel_count_6 + rel_count_7 + rel_count_8 AS fact_count;
