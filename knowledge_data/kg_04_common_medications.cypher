// Neo4j 5.x / AuraDB: run as one Cypher statement.
// Source: https://www.vinmec.com/vie/bai-viet/cac-loai-thuoc-tri-tieu-duong-pho-bien-vi
// Source-derived factual graph; not diagnostic or prescribing guidance.
// requires_review=true: verify before clinical use. Existing node metadata is preserved.
MERGE (source:DiabetesSource {id: "vinmec_diabetes_medications"})
SET source += {id: "vinmec_diabetes_medications", title: "Các loại thuốc trị tiểu đường phổ biến", url: "https://www.vinmec.com/vie/bai-viet/cac-loai-thuoc-tri-tieu-duong-pho-bien-vi", publisher: "Vinmec", language: "vi", reference: "Healthline"}
WITH source
CALL {
  WITH source
  UNWIND [
    {id: "acarbose", name: "Acarbose", category: "medication"},
    {id: "albiglutide", name: "Albiglutide", category: "medication"},
    {id: "alogliptin", name: "Alogliptin", category: "medication"},
    {id: "alpha_glucosidase_inhibitor", name: "Ức chế alpha-glucosidase", category: "drug_class"},
    {id: "antihypertensives", name: "Thuốc hạ huyết áp", category: "drug_class"},
    {id: "aspirin", name: "Aspirin", category: "medication"},
    {id: "beta_cell_destruction", name: "Phá hủy tế bào beta tụy", category: "mechanism"},
    {id: "biguanides", name: "Biguanide", category: "drug_class"},
    {id: "bloating", name: "Đầy bụng", category: "symptom"},
    {id: "blurred_vision", name: "Mờ mắt", category: "symptom"},
    {id: "bromocriptine", name: "Bromocriptine", category: "medication"},
    {id: "canagliflozin", name: "Canagliflozin", category: "medication"},
    {id: "chest_pain", name: "Đau ngực", category: "symptom"},
    {id: "confusion", name: "Lú lẫn", category: "warning_sign"},
    {id: "consult_doctor", name: "Tham khảo bác sĩ", category: "management"},
    {id: "dapagliflozin", name: "Dapagliflozin", category: "medication"},
    {id: "diabetes", name: "Đái tháo đường", category: "disease"},
    {id: "dopamine_agonist", name: "Chủ vận dopamine", category: "drug_class"},
    {id: "dpp4_inhibitor", name: "Ức chế DPP-4", category: "drug_class"},
    {id: "dry_skin", name: "Da khô", category: "symptom"},
    {id: "dulaglutide", name: "Dulaglutide", category: "medication"},
    {id: "dysphagia", name: "Khó nuốt", category: "symptom"},
    {id: "dyspnea", name: "Khó thở", category: "warning_sign"},
    {id: "empagliflozin", name: "Empagliflozin", category: "medication"},
    {id: "exenatide", name: "Exenatide", category: "medication"},
    {id: "fatigue", name: "Mệt mỏi", category: "symptom"},
    {id: "follow_up", name: "Tái khám định kỳ", category: "management"},
    {id: "fruity_breath", name: "Hơi thở mùi trái cây", category: "warning_sign"},
    {id: "gliclazide", name: "Gliclazide", category: "medication"},
    {id: "glimepiride", name: "Glimepiride", category: "medication"},
    {id: "glp1_agonist", name: "Đồng vận GLP-1", category: "drug_class"},
    {id: "glyburide", name: "Glyburide", category: "medication"},
    {id: "hunger", name: "Đói nhiều", category: "symptom"},
    {id: "hypoglycemia", name: "Hạ đường huyết", category: "condition"},
    {id: "hypotension", name: "Hạ huyết áp", category: "symptom"},
    {id: "inactivity", name: "Ít vận động", category: "risk_factor"},
    {id: "increase_insulin_secretion", name: "Tăng tiết insulin", category: "mechanism"},
    {id: "increase_insulin_sensitivity", name: "Tăng nhạy cảm insulin", category: "mechanism"},
    {id: "indigestion", name: "Chậm tiêu", category: "symptom"},
    {id: "insulin", name: "Insulin", category: "hormone"},
    {id: "insulin_aspart", name: "Insulin aspart", category: "medication"},
    {id: "insulin_deficiency", name: "Thiếu insulin", category: "mechanism"},
    {id: "insulin_degludec", name: "Insulin degludec", category: "medication"},
    {id: "insulin_detemir", name: "Insulin detemir", category: "medication"},
    {id: "insulin_glargine", name: "Insulin glargine", category: "medication"},
    {id: "insulin_glulisine", name: "Insulin glulisine", category: "medication"},
    {id: "insulin_intermediate", name: "Insulin tác dụng trung bình", category: "drug_class"},
    {id: "insulin_isophane", name: "Insulin isophane", category: "medication"},
    {id: "insulin_lispro", name: "Insulin lispro", category: "medication"},
    {id: "insulin_long", name: "Insulin tác dụng kéo dài", category: "drug_class"},
    {id: "insulin_mixed", name: "Insulin hỗn hợp", category: "drug_class"},
    {id: "insulin_rapid", name: "Insulin tác dụng nhanh", category: "drug_class"},
    {id: "insulin_regular", name: "Insulin regular", category: "medication"},
    {id: "insulin_resistance", name: "Đề kháng insulin", category: "mechanism"},
    {id: "insulin_short", name: "Insulin tác dụng ngắn", category: "drug_class"},
    {id: "limb_numbness", name: "Tê hoặc đau chi", category: "symptom"},
    {id: "linagliptin", name: "Linagliptin", category: "medication"},
    {id: "lipid_lowering_drugs", name: "Thuốc hạ lipid máu", category: "drug_class"},
    {id: "liraglutide", name: "Liraglutide", category: "medication"},
    {id: "medication_adherence", name: "Tuân thủ đơn thuốc", category: "management"},
    {id: "meglitinides", name: "Meglitinide", category: "drug_class"},
    {id: "metformin", name: "Metformin", category: "medication"},
    {id: "miglitol", name: "Miglitol", category: "medication"},
    {id: "muscle_cramps", name: "Chuột rút", category: "symptom"},
    {id: "nateglinide", name: "Nateglinide", category: "medication"},
    {id: "nausea", name: "Buồn nôn", category: "warning_sign"},
    {id: "no_self_adjust", name: "Không tự đổi liều thuốc", category: "management"},
    {id: "no_share_dose", name: "Không dùng liều thuốc của người khác", category: "management"},
    {id: "overweight", name: "Thừa cân", category: "risk_factor"},
    {id: "pioglitazone", name: "Pioglitazone", category: "medication"},
    {id: "reduce_glucagon", name: "Giảm tiết glucagon", category: "mechanism"},
    {id: "reduce_hepatic_glucose", name: "Giảm sản xuất glucose ở gan", category: "mechanism"},
    {id: "reduce_renal_glucose_reabsorption", name: "Giảm tái hấp thu glucose tại thận", category: "mechanism"},
    {id: "repaglinide", name: "Repaglinide", category: "medication"},
    {id: "rosiglitazone", name: "Rosiglitazone", category: "medication"},
    {id: "saxagliptin", name: "Saxagliptin", category: "medication"},
    {id: "sglt2_inhibitor", name: "Ức chế SGLT2", category: "drug_class"},
    {id: "sitagliptin", name: "Sitagliptin", category: "medication"},
    {id: "slow_carb_breakdown", name: "Làm chậm phân giải carbohydrate", category: "mechanism"},
    {id: "slow_gastric_emptying", name: "Làm chậm rỗng dạ dày", category: "mechanism"},
    {id: "sulfonylureas", name: "Sulfonylurea", category: "drug_class"},
    {id: "tachycardia", name: "Mạch nhanh", category: "symptom"},
    {id: "thiazolidinediones", name: "Thiazolidinedione", category: "drug_class"},
    {id: "thirst", name: "Khát nhiều", category: "symptom"},
    {id: "type1", name: "Tiểu đường type 1", category: "disease"},
    {id: "type2", name: "Tiểu đường type 2", category: "disease"},
    {id: "urination", name: "Tiểu nhiều", category: "symptom"},
    {id: "weakness", name: "Suy yếu", category: "symptom"},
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
    {a: "type2", b: "aspirin", section: "comorbidities", requires_review: true, context: "not glucose-lowering treatment; depends on comorbidity"},
    {a: "type2", b: "lipid_lowering_drugs", section: "comorbidities", requires_review: true, context: "not glucose-lowering treatment; depends on comorbidity"},
    {a: "type2", b: "antihypertensives", section: "comorbidities", requires_review: true, context: "not glucose-lowering treatment; depends on comorbidity"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:ASSOCIATED_MEDICATION_MENTIONED {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_1
}
CALL {
  WITH source
  UNWIND [
    {a: "type1", b: "beta_cell_destruction", section: "type1"},
    {a: "type1", b: "insulin_deficiency", section: "type1"},
    {a: "type2", b: "insulin_resistance", section: "type2"},
    {a: "type2", b: "overweight", section: "type2"},
    {a: "type2", b: "inactivity", section: "type2"},
    {a: "type2", b: "insulin_deficiency", section: "type2"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:ASSOCIATED_WITH {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_2
}
CALL {
  WITH source
  UNWIND [
    {a: "alpha_glucosidase_inhibitor", b: "slow_carb_breakdown", section: "type2_drug_classes"},
    {a: "biguanides", b: "reduce_hepatic_glucose", section: "type2_drug_classes"},
    {a: "biguanides", b: "increase_insulin_sensitivity", section: "type2_drug_classes"},
    {a: "glp1_agonist", b: "increase_insulin_secretion", section: "type2_drug_classes"},
    {a: "glp1_agonist", b: "reduce_glucagon", section: "type2_drug_classes"},
    {a: "glp1_agonist", b: "slow_gastric_emptying", section: "type2_drug_classes"},
    {a: "meglitinides", b: "increase_insulin_secretion", section: "type2_drug_classes"},
    {a: "sglt2_inhibitor", b: "reduce_renal_glucose_reabsorption", section: "type2_drug_classes"},
    {a: "sulfonylureas", b: "increase_insulin_secretion", section: "type2_drug_classes"},
    {a: "thiazolidinediones", b: "increase_insulin_sensitivity", section: "type2_drug_classes"},
    {a: "thiazolidinediones", b: "reduce_hepatic_glucose", section: "type2_drug_classes"}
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
    {a: "insulin_rapid", b: "insulin_aspart", section: "insulin_types"},
    {a: "insulin_rapid", b: "insulin_glulisine", section: "insulin_types"},
    {a: "insulin_rapid", b: "insulin_lispro", section: "insulin_types"},
    {a: "insulin_short", b: "insulin_regular", section: "insulin_types"},
    {a: "insulin_intermediate", b: "insulin_isophane", section: "insulin_types"},
    {a: "insulin_long", b: "insulin_degludec", section: "insulin_types"},
    {a: "insulin_long", b: "insulin_detemir", section: "insulin_types"},
    {a: "insulin_long", b: "insulin_glargine", section: "insulin_types"},
    {a: "alpha_glucosidase_inhibitor", b: "acarbose", section: "type2_drug_classes", requires_review: true},
    {a: "alpha_glucosidase_inhibitor", b: "miglitol", section: "type2_drug_classes", requires_review: true},
    {a: "biguanides", b: "metformin", section: "type2_drug_classes", requires_review: true},
    {a: "dopamine_agonist", b: "bromocriptine", section: "type2_drug_classes", requires_review: true},
    {a: "dpp4_inhibitor", b: "alogliptin", section: "type2_drug_classes", requires_review: true},
    {a: "dpp4_inhibitor", b: "linagliptin", section: "type2_drug_classes", requires_review: true},
    {a: "dpp4_inhibitor", b: "saxagliptin", section: "type2_drug_classes", requires_review: true},
    {a: "dpp4_inhibitor", b: "sitagliptin", section: "type2_drug_classes", requires_review: true},
    {a: "glp1_agonist", b: "albiglutide", section: "type2_drug_classes", requires_review: true},
    {a: "glp1_agonist", b: "dulaglutide", section: "type2_drug_classes", requires_review: true},
    {a: "glp1_agonist", b: "exenatide", section: "type2_drug_classes", requires_review: true},
    {a: "glp1_agonist", b: "liraglutide", section: "type2_drug_classes", requires_review: true},
    {a: "meglitinides", b: "repaglinide", section: "type2_drug_classes", requires_review: true},
    {a: "meglitinides", b: "nateglinide", section: "type2_drug_classes", requires_review: true},
    {a: "sglt2_inhibitor", b: "dapagliflozin", section: "type2_drug_classes", requires_review: true},
    {a: "sglt2_inhibitor", b: "canagliflozin", section: "type2_drug_classes", requires_review: true},
    {a: "sglt2_inhibitor", b: "empagliflozin", section: "type2_drug_classes", requires_review: true},
    {a: "sulfonylureas", b: "glimepiride", section: "type2_drug_classes", requires_review: true},
    {a: "sulfonylureas", b: "gliclazide", section: "type2_drug_classes", requires_review: true},
    {a: "sulfonylureas", b: "glyburide", section: "type2_drug_classes", requires_review: true},
    {a: "thiazolidinediones", b: "rosiglitazone", section: "type2_drug_classes", requires_review: true},
    {a: "thiazolidinediones", b: "pioglitazone", section: "type2_drug_classes", requires_review: true}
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
    {a: "insulin", b: "insulin_rapid", section: "insulin_types"},
    {a: "insulin", b: "insulin_short", section: "insulin_types"},
    {a: "insulin", b: "insulin_intermediate", section: "insulin_types"},
    {a: "insulin", b: "insulin_long", section: "insulin_types"},
    {a: "insulin", b: "insulin_mixed", section: "insulin_types"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:HAS_SUBTYPE {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_5
}
CALL {
  WITH source
  UNWIND [
    {a: "type1", b: "weakness", section: "type1_acute"},
    {a: "type1", b: "fatigue", section: "type1_acute"},
    {a: "type1", b: "muscle_cramps", section: "type1_acute"},
    {a: "type1", b: "dry_skin", section: "type1_acute"},
    {a: "type1", b: "tachycardia", section: "type1_acute"},
    {a: "type1", b: "hypotension", section: "type1_acute"},
    {a: "type1", b: "confusion", section: "type1_acute"},
    {a: "type1", b: "nausea", section: "type1_acute"},
    {a: "type1", b: "dyspnea", section: "type1_acute"},
    {a: "type1", b: "fruity_breath", section: "type1_acute"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:HAS_WARNING_SIGN {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_6
}
CALL {
  WITH source
  UNWIND [
    {a: "meglitinides", b: "hypoglycemia", section: "type2_drug_classes"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MAY_HAVE_ADVERSE_EFFECT {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_7
}
CALL {
  WITH source
  UNWIND [
    {a: "type1", b: "hunger", section: "type1"},
    {a: "type1", b: "thirst", section: "type1"},
    {a: "type1", b: "urination", section: "type1"},
    {a: "type1", b: "weight_loss", section: "type1"},
    {a: "type1", b: "blurred_vision", section: "type1_chronic"},
    {a: "type1", b: "chest_pain", section: "type1_chronic"},
    {a: "type1", b: "limb_numbness", section: "type1_chronic"},
    {a: "type1", b: "bloating", section: "type1_chronic"},
    {a: "type1", b: "indigestion", section: "type1_chronic"},
    {a: "type1", b: "dysphagia", section: "type1_chronic"}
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
    {a: "type1", b: "insulin", section: "type1"},
    {a: "type2", b: "alpha_glucosidase_inhibitor", section: "type2_drug_classes", requires_review: true, context: "examples in source; verify current approval and suitability"},
    {a: "type2", b: "biguanides", section: "type2_drug_classes", requires_review: true, context: "examples in source; verify current approval and suitability"},
    {a: "type2", b: "dopamine_agonist", section: "type2_drug_classes", requires_review: true, context: "examples in source; verify current approval and suitability"},
    {a: "type2", b: "dpp4_inhibitor", section: "type2_drug_classes", requires_review: true, context: "examples in source; verify current approval and suitability"},
    {a: "type2", b: "glp1_agonist", section: "type2_drug_classes", requires_review: true, context: "examples in source; verify current approval and suitability"},
    {a: "type2", b: "meglitinides", section: "type2_drug_classes", requires_review: true, context: "examples in source; verify current approval and suitability"},
    {a: "type2", b: "sglt2_inhibitor", section: "type2_drug_classes", requires_review: true, context: "examples in source; verify current approval and suitability"},
    {a: "type2", b: "sulfonylureas", section: "type2_drug_classes", requires_review: true, context: "examples in source; verify current approval and suitability"},
    {a: "type2", b: "thiazolidinediones", section: "type2_drug_classes", requires_review: true, context: "examples in source; verify current approval and suitability"}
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
    {a: "diabetes", b: "consult_doctor", section: "safe_use"},
    {a: "diabetes", b: "no_self_adjust", section: "safe_use"},
    {a: "diabetes", b: "no_share_dose", section: "safe_use"},
    {a: "diabetes", b: "medication_adherence", section: "safe_use"},
    {a: "diabetes", b: "follow_up", section: "safe_use"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:REQUIRES_ACTION {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_10
}
RETURN source.id AS source_id, concept_count,
       rel_count_1 + rel_count_2 + rel_count_3 + rel_count_4 + rel_count_5 + rel_count_6 + rel_count_7 + rel_count_8 + rel_count_9 + rel_count_10 AS fact_count;
