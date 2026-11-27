from medical_core.graph_db.neo4j_client import execute_query

def get_all_diseases() -> list[dict]:
    """Lấy danh sách tất cả bệnh có trong đồ thị tri thức."""
    query = """
        MATCH (b:Disease)
        RETURN b.y_id AS id,
               b.y_name AS name,
               b.y_source AS source
        ORDER BY name
    """
    return execute_query(query)


def get_all_drugs() -> list[dict]:
    """Lấy danh sách tất cả thuốc có trong đồ thị tri thức."""
    query = """
        MATCH (d:Drug)
        RETURN d.x_id AS id,
               d.x_name AS name,
               d.x_source AS source
        ORDER BY name
    """
    return execute_query(query)


def get_drugs_by_disease(disease_name: str) -> list[dict]:
    """
    Truy xuất các thuốc có quan hệ chỉ định (INDICATION) điều trị bệnh từ Neo4j Knowledge Graph.
    
    Args:
        disease_name: Tên bệnh (ví dụ: 'diabetes', 'type 2 diabetes', 'hypertension')
    """
    query = """
        MATCH (b:Disease)-[r:INDICATION]->(d:Drug)
        WHERE toLower(b.y_name) CONTAINS toLower($disease_name)
        RETURN DISTINCT d.x_id AS id,
                        d.x_name AS name,
                        d.x_source AS source,
                        r.relation AS relation
        ORDER BY name
    """
    return execute_query(query, {"disease_name": disease_name.strip()})


def get_diseases_by_drug(drug_name: str) -> list[dict]:
    """
    Truy xuất các bệnh mà thuốc được chỉ định điều trị từ Neo4j Knowledge Graph.
    
    Args:
        drug_name: Tên thuốc (ví dụ: 'metformin', 'insulin')
    """
    query = """
        MATCH (b:Disease)-[:INDICATION]->(d:Drug)
        WHERE toLower(d.x_name) CONTAINS toLower($drug_name)
        RETURN DISTINCT b.y_id AS id,
                        b.y_name AS name,
                        b.y_source AS source
        ORDER BY name
    """
    return execute_query(query, {"drug_name": drug_name.strip()})


def search_drugs(keyword: str) -> list[dict]:
    """
    Tìm kiếm thông tin thuốc theo từ khóa trong Neo4j Knowledge Graph.
    
    Args:
        keyword: Từ khóa tìm kiếm
    """
    if not keyword.strip():
        return []

    query = """
        MATCH (d:Drug)
        WHERE toLower(d.x_name) CONTAINS toLower($keyword)
        RETURN d.x_id AS id,
               d.x_name AS name,
               d.x_source AS source
        ORDER BY name
    """
    return execute_query(query, {"keyword": keyword.strip()})
