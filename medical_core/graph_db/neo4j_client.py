import os
from pathlib import Path
from neo4j import GraphDatabase, Driver
from dotenv import load_dotenv

# Tự động tải các biến môi trường từ file .env ở thư mục gốc dự án
env_path = Path(__file__).resolve().parent.parent.parent / ".env"
load_dotenv(dotenv_path=env_path)

NEO4J_URI = os.getenv("NEO4J_URI")
NEO4J_USERNAME = os.getenv("NEO4J_USERNAME")
NEO4J_PASSWORD = os.getenv("NEO4J_PASSWORD")
NEO4J_DATABASE = os.getenv("NEO4J_DATABASE")

_driver: Driver | None = None

def init_neo4j_driver() -> Driver:
    """
    Khởi tạo driver kết nối Neo4j từ cấu hình trong .env.
    Được gọi ngay khi khởi động ứng dụng/agent.
    """
    global _driver
    if _driver is None:
        if not NEO4J_URI or not NEO4J_USERNAME or not NEO4J_PASSWORD:
            raise ValueError("Thiếu cấu hình NEO4J_URI, NEO4J_USERNAME hoặc NEO4J_PASSWORD trong file .env!")
        
        _driver = GraphDatabase.driver(
            NEO4J_URI,
            auth=(NEO4J_USERNAME, NEO4J_PASSWORD)
        )
        # Kiểm tra kết nối
        _driver.verify_connectivity()
        print(f"[Neo4j] Đã kết nối thành công tới Neo4j Aura: {NEO4J_URI} (database: {NEO4J_DATABASE or 'default'})")
    return _driver

def get_driver() -> Driver:
    """Lấy instance Neo4j Driver hiện tại (nếu chưa init sẽ tự động init)."""
    global _driver
    if _driver is None:
        return init_neo4j_driver()
    return _driver

def close_neo4j_driver():
    """Đóng driver kết nối Neo4j khi tắt ứng dụng."""
    global _driver
    if _driver is not None:
        _driver.close()
        _driver = None
        print("[Neo4j] Đã đóng kết nối Neo4j.")

def execute_query(query: str, parameters: dict | None = None) -> list[dict]:
    """
    Thực thi truy vấn Cypher và trả về danh sách các bản ghi dạng dict.
    """
    driver = get_driver()
    db = NEO4J_DATABASE if NEO4J_DATABASE else None
    
    with driver.session(database=db) as session:
        result = session.run(query, parameters or {})
        return [record.data() for record in result]
