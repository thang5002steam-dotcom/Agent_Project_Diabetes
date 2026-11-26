// Neo4j 5.x / AuraDB: run as one Cypher statement.
// Source: https://www.vinmec.com/vie/bai-viet/benh-nhan-tieu-duong-nen-duoc-tiem-cac-loai-vac-xin-nay-hang-nam-vi
// Source-derived factual graph; not diagnostic or prescribing guidance.
// requires_review=true: verify before clinical use. Existing node metadata is preserved.
MERGE (source:DiabetesSource {id: "vinmec_diabetes_vaccines"})
SET source += {id: "vinmec_diabetes_vaccines", title: "Bệnh nhân tiểu đường nên được tiêm các loại vắc xin này hàng năm", url: "https://www.vinmec.com/vie/bai-viet/benh-nhan-tieu-duong-nen-duoc-tiem-cac-loai-vac-xin-nay-hang-nam-vi", publisher: "Vinmec", language: "vi"}
WITH source
CALL {
  WITH source
  UNWIND [
    {id: "consult_doctor", name: "Tham khảo bác sĩ", category: "management"},
    {id: "diabetes", name: "Đái tháo đường", category: "disease"},
    {id: "diphtheria", name: "Bạch hầu", category: "disease"},
    {id: "dtap", name: "DTaP", category: "vaccine"},
    {id: "hepatitis_b", name: "Viêm gan B", category: "disease"},
    {id: "hepatitis_b_vaccine", name: "Vắc xin viêm gan B", category: "vaccine"},
    {id: "hpv_disease", name: "Bệnh do HPV", category: "disease"},
    {id: "hpv_vaccine", name: "Vắc xin HPV", category: "vaccine"},
    {id: "immune_vulnerability", name: "Tăng nguy cơ nhiễm trùng", category: "mechanism"},
    {id: "infection", name: "Nhiễm khuẩn", category: "complication"},
    {id: "influenza", name: "Cúm", category: "disease"},
    {id: "influenza_vaccine", name: "Vắc xin cúm", category: "vaccine"},
    {id: "meningitis", name: "Viêm màng não", category: "complication"},
    {id: "pcv13", name: "PCV13", category: "vaccine"},
    {id: "pertussis", name: "Ho gà", category: "disease"},
    {id: "pneumococcal", name: "Bệnh do phế cầu", category: "disease"},
    {id: "pneumonia", name: "Viêm phổi", category: "complication"},
    {id: "ppsv23", name: "PPSV23", category: "vaccine"},
    {id: "sepsis", name: "Nhiễm trùng huyết", category: "complication"},
    {id: "tdap", name: "Tdap", category: "vaccine"},
    {id: "tetanus", name: "Uốn ván", category: "disease"},
    {id: "vaccination", name: "Tiêm chủng", category: "management"},
    {id: "varicella", name: "Thủy đậu", category: "disease"},
    {id: "varicella_vaccine", name: "Vắc xin thủy đậu", category: "vaccine"},
    {id: "zoster", name: "Zona", category: "disease"},
    {id: "zoster_vaccine", name: "Vắc xin zona", category: "vaccine"}
  ] AS row
  MERGE (n:DiabetesConcept {id: row.id})
  ON CREATE SET n += row
  MERGE (source)-[:MENTIONS]->(n)
  RETURN count(*) AS concept_count
}
CALL {
  WITH source
  UNWIND [
    {a: "diabetes", b: "immune_vulnerability", section: "background"},
    {a: "diabetes", b: "infection", section: "background"},
    {a: "influenza_vaccine", b: "vaccination", section: "influenza", requires_review: true, reported_interval: "annual"}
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
    {a: "diabetes", b: "vaccination", section: "prevention", context: "infection prevention, not glucose treatment"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MANAGED_BY {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_2
}
CALL {
  WITH source
  UNWIND [
    {a: "influenza", b: "pneumonia", section: "influenza"},
    {a: "influenza", b: "sepsis", section: "influenza"},
    {a: "pneumococcal", b: "pneumonia", section: "pneumococcal"},
    {a: "pneumococcal", b: "sepsis", section: "pneumococcal"},
    {a: "pneumococcal", b: "meningitis", section: "pneumococcal"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:MAY_HAVE_COMPLICATION {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_3
}
CALL {
  WITH source
  UNWIND [
    {a: "vaccination", b: "consult_doctor", section: "prevention", context: "clinical screening and individualized schedule"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:REQUIRES_ACTION {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_4
}
CALL {
  WITH source
  UNWIND [
    {a: "influenza_vaccine", b: "influenza", section: "vaccine_types"},
    {a: "ppsv23", b: "pneumococcal", section: "vaccine_types"},
    {a: "pcv13", b: "pneumococcal", section: "vaccine_types"},
    {a: "hepatitis_b_vaccine", b: "hepatitis_b", section: "vaccine_types"},
    {a: "dtap", b: "diphtheria", section: "vaccine_types"},
    {a: "dtap", b: "pertussis", section: "vaccine_types"},
    {a: "dtap", b: "tetanus", section: "vaccine_types"},
    {a: "tdap", b: "diphtheria", section: "vaccine_types"},
    {a: "tdap", b: "pertussis", section: "vaccine_types"},
    {a: "tdap", b: "tetanus", section: "vaccine_types"},
    {a: "varicella_vaccine", b: "varicella", section: "vaccine_types"},
    {a: "zoster_vaccine", b: "zoster", section: "vaccine_types"},
    {a: "hpv_vaccine", b: "hpv_disease", section: "vaccine_types"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:TARGETS_DISEASE {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_5
}
CALL {
  WITH source
  UNWIND [
    {a: "diabetes", b: "influenza_vaccine", section: "vaccine_types", requires_review: true, context: "eligibility and schedule require current local guidance"},
    {a: "diabetes", b: "ppsv23", section: "vaccine_types", requires_review: true, context: "eligibility and schedule require current local guidance"},
    {a: "diabetes", b: "pcv13", section: "vaccine_types", requires_review: true, context: "eligibility and schedule require current local guidance"},
    {a: "diabetes", b: "hepatitis_b_vaccine", section: "vaccine_types", requires_review: true, context: "eligibility and schedule require current local guidance"},
    {a: "diabetes", b: "dtap", section: "vaccine_types", requires_review: true, context: "eligibility and schedule require current local guidance"},
    {a: "diabetes", b: "tdap", section: "vaccine_types", requires_review: true, context: "eligibility and schedule require current local guidance"},
    {a: "diabetes", b: "varicella_vaccine", section: "vaccine_types", requires_review: true, context: "eligibility and schedule require current local guidance"},
    {a: "diabetes", b: "zoster_vaccine", section: "vaccine_types", requires_review: true, context: "eligibility and schedule require current local guidance"},
    {a: "diabetes", b: "hpv_vaccine", section: "vaccine_types", requires_review: true, context: "eligibility and schedule require current local guidance"}
  ] AS row
  MATCH (a:DiabetesConcept {id: row.a})
  MATCH (b:DiabetesConcept {id: row.b})
  MERGE (a)-[r:VACCINE_MENTIONED {source_id: source.id}]->(b)
  SET r += row, r.a = null, r.b = null
  RETURN count(*) AS rel_count_6
}
RETURN source.id AS source_id, concept_count,
       rel_count_1 + rel_count_2 + rel_count_3 + rel_count_4 + rel_count_5 + rel_count_6 AS fact_count;
