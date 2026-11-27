from medical_core.graph_db.neo4j_client import execute_query


def get_diabetes_symptoms_and_warnings(condition_name: str = "diabetes") -> list[dict]:
    """
    Truy xuất danh sách các triệu chứng (symptoms), dấu hiệu cảnh báo (warning signs)
    và biến chứng (complications) của bệnh tiểu đường hoặc các thể bệnh (tiểu đường type 1, type 2, tiền tiểu đường)
    từ đồ thị tri thức Vinmec Neo4j.

    Args:
        condition_name: Tên hoặc từ khóa bệnh (mặc định 'diabetes', có thể là 'tiểu đường type 1', 'tiểu đường type 2', 'tiền tiểu đường').
    """
    query = """
        MATCH (d:DiabetesConcept)
        WHERE toLower(d.name) CONTAINS toLower($condition_name) 
           OR toLower(d.id) CONTAINS toLower($condition_name)
        MATCH (d)-[r:MAY_HAVE_SYMPTOM|HAS_WARNING_SIGN|MAY_HAVE_COMPLICATION]->(s:DiabetesConcept)
        RETURN DISTINCT d.name AS condition,
                        type(r) AS relation_type,
                        s.name AS symptom_or_complication,
                        s.category AS category,
                        r.section AS section
        ORDER BY relation_type, symptom_or_complication
    """
    return execute_query(query, {"condition_name": condition_name.strip()})


def get_diabetes_complications(disease_keyword: str = "diabetes") -> list[dict]:
    """
    Truy xuất các biến chứng nguy hiểm của bệnh tiểu đường (tổn thương thận, tim, mắt, thần kinh, hôn mê,...).

    Args:
        disease_keyword: Từ khóa bệnh (ví dụ: 'tiểu đường', 'type 1', 'type 2').
    """
    query = """
        MATCH (d:DiabetesConcept)-[r:MAY_HAVE_COMPLICATION]->(c:DiabetesConcept)
        WHERE toLower(d.name) CONTAINS toLower($disease_keyword) 
           OR toLower(d.id) CONTAINS toLower($disease_keyword)
        RETURN DISTINCT d.name AS disease,
                        c.name AS complication,
                        c.category AS category
        ORDER BY complication
    """
    return execute_query(query, {"disease_keyword": disease_keyword.strip()})


def get_diabetes_diet_and_lifestyle(keyword: str = "") -> list[dict]:
    """
    Truy vấn kiến thức dinh dưỡng, thực phẩm nên ăn, thực phẩm nên hạn chế,
    các loại rau củ, trái cây, chỉ số GI/GL và lối sống quản lý bệnh tiểu đường từ Vinmec.

    Args:
        keyword: Tên thực phẩm hoặc chủ đề dinh dưỡng (ví dụ: 'trái cây', 'rau', 'vận động', 'ăn uống', hoặc để trống để lấy tổng quan).
    """
    if keyword.strip():
        query = """
            MATCH (a:DiabetesConcept)-[r:LIMITS_FOOD|PREFERS_FOOD|MANAGED_BY|CONTAINS_NUTRIENT|HAS_REPORTED_GI|HAS_REPORTED_GL]->(b:DiabetesConcept)
            WHERE toLower(a.name) CONTAINS toLower($keyword) 
               OR toLower(b.name) CONTAINS toLower($keyword)
               OR toLower(type(r)) CONTAINS toLower($keyword)
            RETURN DISTINCT a.name AS concept_a,
                            type(r) AS recommendation_type,
                            b.name AS concept_b,
                            r.context AS context
            LIMIT 30
        """
        return execute_query(query, {"keyword": keyword.strip()})
    else:
        query = """
            MATCH (d:DiabetesConcept)-[r:MANAGED_BY|PREFERS_FOOD|LIMITS_FOOD]->(m:DiabetesConcept)
            WHERE toLower(d.id) CONTAINS 'diabetes' OR toLower(d.name) CONTAINS 'tiểu đường'
            RETURN DISTINCT d.name AS condition,
                            type(r) AS management_type,
                            m.name AS action_or_food,
                            m.category AS category
            ORDER BY management_type, action_or_food
            LIMIT 40
        """
        return execute_query(query)


def get_diabetes_subtypes_and_progressions() -> list[dict]:
    """
    Truy xuất các phân loại thể bệnh tiểu đường (tiểu đường thai kỳ, type 1, type 2, tiền tiểu đường, LADA, MODY,...)
    và quy luật tiến triển bệnh lý.
    """
    query = """
        MATCH (d:DiabetesConcept)-[r:HAS_SUBTYPE|MAY_PROGRESS_TO]->(s:DiabetesConcept)
        RETURN d.name AS from_concept,
               type(r) AS relation_type,
               s.name AS to_concept,
               s.category AS category
        ORDER BY from_concept
    """
    return execute_query(query)


def get_diabetes_supplements_and_vaccines(topic: str = "all") -> list[dict]:
    """
    Truy xuất thông tin thảo mộc, thực phẩm bổ sung hỗ trợ và các loại vắc-xin khuyến cáo cho bệnh nhân tiểu đường.

    Args:
        topic: 'supplements' (thảo mộc, chất bổ sung), 'vaccines' (vắc xin) hoặc 'all'.
    """
    if topic.lower() == "supplements":
        rel_pattern = "SUPPLEMENT_MENTIONED|POTENTIAL_EFFECT_ON"
    elif topic.lower() == "vaccines":
        rel_pattern = "VACCINE_MENTIONED|TARGETS_DISEASE"
    else:
        rel_pattern = "SUPPLEMENT_MENTIONED|VACCINE_MENTIONED"

    query = f"""
        MATCH (d:DiabetesConcept)-[r:{rel_pattern}]->(item:DiabetesConcept)
        RETURN DISTINCT d.name AS target,
                        type(r) AS relation_type,
                        item.name AS item_name,
                        item.category AS category,
                        r.context AS context
        ORDER BY item_name
        LIMIT 30
    """
    return execute_query(query)


def search_diabetes_knowledge(keyword: str) -> list[dict]:
    """
    Tìm kiếm thông tin tri thức tổng quát về bệnh tiểu đường theo từ khóa trên đồ thị Neo4j.

    Args:
        keyword: Khái niệm cần tìm (ví dụ: 'đường huyết', 'insulin', 'A1C', 'mệt mỏi', 'táo', 'trái cây',...)
    """
    if not keyword.strip():
        return []

    query = """
        MATCH (a:DiabetesConcept)-[r]->(b:DiabetesConcept)
        WHERE toLower(a.name) CONTAINS toLower($keyword) 
           OR toLower(b.name) CONTAINS toLower($keyword)
        RETURN a.name AS concept_a,
               type(r) AS relationship,
               b.name AS concept_b,
               r.context AS context
        LIMIT 25
    """
    return execute_query(query, {"keyword": keyword.strip()})
