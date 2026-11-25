import os
from pathlib import Path
from dotenv import load_dotenv
from google.adk.agents import Agent
from google.adk.models.google_llm import Gemini
from google.genai.types import HttpRetryOptions

from src.rl_router import RLRootAgent, RLRouter

# 1. Nạp biến môi trường từ .env
env_path = Path(__file__).resolve().parent.parent / ".env"
load_dotenv(dotenv_path=env_path)

# 2. Khởi tạo kết nối Neo4j ngay khi module/ADK Web khởi động
from src.neo4j.connection import init_neo4j_driver
try:
    init_neo4j_driver()
except Exception as e:
    print(f"[Warning] Khởi tạo Neo4j ban đầu gặp lỗi: {e}")

# 3. Hàm tiện ích đọc nội dung file prompt markdown
SRC_DIR = Path(__file__).resolve().parent

def load_instruction(prompt_path: Path) -> str:
    """Đọc instruction từ file prompt.md với mã hóa utf-8."""
    if not prompt_path.exists():
        raise FileNotFoundError(f"Không tìm thấy file prompt: {prompt_path}")
    with open(prompt_path, "r", encoding="utf-8") as f:
        return f.read().strip()

# Đường dẫn đến các file prompt riêng của từng agent
DRUG_RECOMMENDATION_PROMPT = SRC_DIR / "drug_recommendation" / "prompt.md"
DIABETES_CLASSIFIER_PROMPT = SRC_DIR / "diabetes_classifier" / "prompt.md"
DIABETES_INFORMATION_PROMPT = SRC_DIR / "diabetes_information" / "prompt.md"

# 4. Import các hàm nghiệp vụ của từng agent
from src.drug_recommendation.retriever import (
    get_drugs_by_disease,
    get_diseases_by_drug,
    search_drugs,
    get_all_diseases,
    get_all_drugs
)
from src.diabetes_classifier.classifier import classify_diabetes
from src.diabetes_information.retriever import (
    get_diabetes_symptoms_and_warnings,
    get_diabetes_complications,
    get_diabetes_diet_and_lifestyle,
    get_diabetes_subtypes_and_progressions,
    get_diabetes_supplements_and_vaccines,
    search_diabetes_knowledge
)

# Cấu hình Model phân bổ: Sub-agents đọc từ .env kèm retry khi gặp 429/503, Root dùng RL Router
SUB_AGENT_MODEL_NAME = os.getenv("SUB_AGENT_MODEL", "gemini-3.1-flash-lite")
SUB_AGENT_MODEL = Gemini(
    model=SUB_AGENT_MODEL_NAME,
    retry_options=HttpRetryOptions(
        attempts=5,
        initial_delay=3.0,
        max_delay=30.0,
        http_status_codes=[429, 503],
    ),
)

# ==============================================================================
# ĐỊNH NGHĨA 3 CHUYÊN GIA CON (SUB-AGENTS) - LOAD INSTRUCTION TỪ PROMPT.MD
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. DRUG RECOMMENDATION AGENT (GraphRAG + Neo4j)
# ------------------------------------------------------------------------------
drug_recommendation_agent = Agent(
    name="drug_recommendation_agent",
    model=SUB_AGENT_MODEL,
    description="Chuyên gia tư vấn và đề xuất thuốc dựa trên đồ thị tri thức y tế Neo4j (GraphRAG).",
    instruction=load_instruction(DRUG_RECOMMENDATION_PROMPT),
    tools=[
        get_drugs_by_disease,
        get_diseases_by_drug,
        search_drugs,
        get_all_diseases,
        get_all_drugs
    ]
)

# ------------------------------------------------------------------------------
# 2. DIABETES CLASSIFIER AGENT (Call to Model Joblib)
# ------------------------------------------------------------------------------
diabetes_classifier_agent = Agent(
    name="diabetes_classifier_agent",
    model=SUB_AGENT_MODEL,
    description="Chuyên gia chẩn đoán và dự đoán nguy cơ mắc bệnh tiểu đường dựa trên mô hình học máy đã huấn luyện.",
    instruction=load_instruction(DIABETES_CLASSIFIER_PROMPT),
    tools=[classify_diabetes]
)

# ------------------------------------------------------------------------------
# 3. DIABETES INFORMATION AGENT (GraphRAG + Neo4j Vinmec Knowledge Graph)
# ------------------------------------------------------------------------------
diabetes_information_agent = Agent(
    name="diabetes_information_agent",
    model=SUB_AGENT_MODEL,
    description="Chuyên viên cung cấp kiến thức bệnh học, triệu chứng, biến chứng, dinh dưỡng và lối sống về bệnh tiểu đường từ đồ thị tri thức Vinmec Neo4j (GraphRAG).",
    instruction=load_instruction(DIABETES_INFORMATION_PROMPT),
    tools=[
        get_diabetes_symptoms_and_warnings,
        get_diabetes_complications,
        get_diabetes_diet_and_lifestyle,
        get_diabetes_subtypes_and_progressions,
        get_diabetes_supplements_and_vaccines,
        search_diabetes_knowledge
    ]
)


# ==============================================================================
# ROOT AGENT (RL ROUTER ĐIỀU PHỐI CHÍNH)
# ==============================================================================
RL_ROUTER_MODEL_PATH = (
    Path(__file__).resolve().parent.parent
    / "RL_router"
    / "q_router_outputs"
    / "rl_router_text.joblib"
)
rl_router = RLRouter(RL_ROUTER_MODEL_PATH)

root_agent = RLRootAgent(
    name="root_medical_router",
    description="Trợ lý y tế thông minh sử dụng RL Router (Q-learning) điều phối các yêu cầu về bệnh tiểu đường, thuốc và chẩn đoán.",
    router=rl_router,
    sub_agents=[
        drug_recommendation_agent,
        diabetes_classifier_agent,
        diabetes_information_agent,
    ],
)
