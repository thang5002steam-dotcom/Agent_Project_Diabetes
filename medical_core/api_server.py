from __future__ import annotations

import os
import time
import uuid
from pathlib import Path
from typing import Any, Optional

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles
from google.adk.runners import InMemoryRunner
from google.genai import types
from pydantic import BaseModel, Field

from medical_core.routing_actions import ACTION_AGENT_MAP, RouterAction
from medical_core.multi_agent_hub import SUB_AGENT_MODEL_NAME, rl_router, root_agent
from medical_core.risk_predictor.ml_predictor import (
    _get_numeric_defaults,
    classify_diabetes,
    get_classifier,
)
from medical_core.graph_db.neo4j_client import execute_query, get_driver

APP_NAME = "diacare_medical_assistant"
DEFAULT_USER_ID = "web_patient_user"
STATIC_DIR = Path(__file__).resolve().parent / "ui_assets"

app = FastAPI(
    title="MedAI Diabetes Assistant - Multi-Agent & RL Router",
    description="Giao diện Trợ lý Y tế Thông minh hỗ trợ tư vấn, tra cứu thuốc và dự đoán nguy cơ tiểu đường.",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

runner = InMemoryRunner(agent=root_agent, app_name=APP_NAME)

# Metadata mô tả thân thiện cho từng Sub-Agent và Action
AGENT_METADATA: dict[str, dict[str, str]] = {
    "root_medical_router": {
        "label": "RL Medical Router",
        "role": "Điều phối viên Q-Learning",
        "color": "indigo",
        "badge_bg": "#EEF2FF",
        "badge_text": "#4F46E5",
    },
    "diabetes_information_agent": {
        "label": "Chuyên gia Kiến thức Bệnh học",
        "role": "Vinmec Knowledge Graph (Neo4j)",
        "color": "emerald",
        "badge_bg": "#ECFDF5",
        "badge_text": "#059669",
    },
    "drug_recommendation_agent": {
        "label": "Chuyên gia Tư vấn Dược phẩm",
        "role": "Drug-Disease GraphRAG (Neo4j)",
        "color": "sky",
        "badge_bg": "#E0F2FE",
        "badge_text": "#0284C7",
    },
    "diabetes_classifier_agent": {
        "label": "Chuyên gia Dự đoán Nguy cơ",
        "role": "Machine Learning Classifier (8 Chỉ số)",
        "color": "amber",
        "badge_bg": "#FEF3C7",
        "badge_text": "#D97706",
    },
}

ACTION_DESCRIPTIONS: dict[str, str] = {
    "NO_TOOL": "Phản hồi giao tiếp trực tiếp (Không cần gọi công cụ)",
    "SEARCH_DISEASE": "Tra cứu đồ thị tri thức bệnh học Vinmec (Neo4j)",
    "LOOKUP_MEDICATION": "Tra cứu đồ thị thuốc và chỉ định điều trị (Neo4j)",
    "PREDICT": "Dự đoán nguy cơ tiểu đường bằng mô hình Học máy",
    "PREDICT_SEARCH": "Kết hợp: Dự đoán nguy cơ ML + Tra cứu kiến thức bệnh học",
    "PREDICT_MEDICATION": "Kết hợp: Dự đoán nguy cơ ML + Tư vấn thông tin thuốc",
    "SEARCH_MEDICATION": "Kết hợp: Kiến thức bệnh học + Tư vấn thuốc điều trị",
    "ALL": "Kích hoạt toàn diện cả 3 Chuyên gia (Dự đoán + Bệnh học + Thuốc)",
    "ASK_CLARIFY": "Yêu cầu bổ sung đủ 8 chỉ số sinh hiệu để dự đoán chính xác",
}


class ChatRequest(BaseModel):
    message: str = Field(..., min_length=1, description="Câu hỏi của người dùng")
    session_id: Optional[str] = Field(default=None, description="ID phiên trò chuyện")


class PredictRequest(BaseModel):
    gender: str = Field(default="Female", description="Male, Female, hoặc Other")
    age: float = Field(default=45.0, ge=1, le=120)
    hypertension: int = Field(default=0, ge=0, le=1)
    heart_disease: int = Field(default=0, ge=0, le=1)
    smoking_history: str = Field(default="never")
    bmi: float = Field(default=24.5, ge=10.0, le=70.0)
    HbA1c_level: float = Field(default=5.6, ge=3.0, le=20.0)
    blood_glucose_level: float = Field(default=110.0, ge=40.0, le=500.0)


def _compute_router_details(question: str) -> dict[str, Any]:
    """Lấy quyết định định tuyến từ RLRouter kèm điểm Q-value cho từng hành động."""
    decision = rl_router.route(question)
    q_scores: list[dict[str, Any]] = []
    try:
        vec = rl_router._vectorizer.transform([question.strip()])
        raw_scores = rl_router._q_model.predict(vec)[0]
        paired = [
            {
                "action": act_name,
                "score": round(float(score), 4),
                "description": ACTION_DESCRIPTIONS.get(act_name, act_name),
            }
            for act_name, score in zip(rl_router._actions, raw_scores)
        ]
        q_scores = sorted(paired, key=lambda x: x["score"], reverse=True)
    except Exception:
        pass

    agents_info = [
        {
            "name": ag_name,
            **AGENT_METADATA.get(
                ag_name,
                {
                    "label": ag_name,
                    "role": "Sub-Agent",
                    "color": "teal",
                    "badge_bg": "#F0FDFA",
                    "badge_text": "#0D9488",
                },
            ),
        }
        for ag_name in decision.agents
    ]

    return {
        "action": decision.action.name,
        "action_code": int(decision.action),
        "action_description": ACTION_DESCRIPTIONS.get(
            decision.action.name, decision.action.name
        ),
        "mode": decision.mode,
        "agents": decision.agents,
        "agents_info": agents_info,
        "top_q_scores": q_scores[:4],
    }


def _summarize_tool_result(response_data: Any) -> str:
    """Tạo tóm tắt ngắn gọn kết quả trả về từ Tool (Neo4j hoặc ML Model)."""
    if isinstance(response_data, dict):
        res = response_data.get("result", response_data)
    else:
        res = response_data

    if isinstance(res, list):
        count = len(res)
        if count == 0:
            return "Không tìm thấy bản ghi nào trong Neo4j."
        sample = res[:3]
        preview_items = []
        for item in sample:
            if isinstance(item, dict):
                vals = [str(v) for v in list(item.values())[:3] if v is not None]
                preview_items.append(" → ".join(vals))
            else:
                preview_items.append(str(item))
        suffix = f" (+{count - 3} kết quả khác)" if count > 3 else ""
        return f"Truy xuất {count} kết quả từ Neo4j: " + "; ".join(preview_items) + suffix

    if isinstance(res, dict):
        if "prediction_label" in res:
            return (
                f"Kết quả ML: {res.get('prediction_label')} "
                f"(Độ tự tin: {res.get('confidence_percentage')})"
            )
        return ", ".join(f"{k}: {v}" for k, v in list(res.items())[:4])

    return str(res)[:220]


_status_cache: dict[str, Any] = {"timestamp": 0.0, "data": None}


@app.get("/api/status")
async def get_system_status() -> dict[str, Any]:
    """Kiểm tra trạng thái hoạt động của RL Router, ML Classifier và Neo4j Aura."""
    now = time.time()
    if _status_cache["data"] and (now - _status_cache["timestamp"] < 30.0):
        return _status_cache["data"]

    # 1. Kiểm tra ML Classifier
    classifier_ok = False
    defaults = {}
    try:
        clf = get_classifier()
        defaults = {k: round(v, 2) for k, v in _get_numeric_defaults(clf).items()}
        classifier_ok = True
    except Exception:
        classifier_ok = False

    # 2. Kiểm tra RL Router
    router_ok = rl_router is not None and len(getattr(rl_router, "_actions", [])) == 9

    # 3. Kiểm tra Neo4j
    neo4j_ok = False
    neo4j_stats = {"diseases": 0, "drugs": 0, "diabetes_concepts": 0}
    try:
        get_driver()
        counts = execute_query(
            """
            MATCH (n)
            RETURN labels(n)[0] AS label, count(n) AS total
            """
        )
        for row in counts:
            lbl = row.get("label")
            tot = int(row.get("total", 0))
            if lbl == "Disease":
                neo4j_stats["diseases"] = tot
            elif lbl == "Drug":
                neo4j_stats["drugs"] = tot
            elif lbl == "DiabetesConcept":
                neo4j_stats["diabetes_concepts"] = tot
        neo4j_ok = True
    except Exception:
        neo4j_ok = False

    data = {
        "status": "ready",
        "llm_model": SUB_AGENT_MODEL_NAME,
        "rl_router": {
            "ready": router_ok,
            "num_actions": len(getattr(rl_router, "_actions", [])),
            "actions": list(ACTION_DESCRIPTIONS.keys()),
        },
        "ml_classifier": {
            "ready": classifier_ok,
            "defaults": defaults,
        },
        "neo4j": {
            "ready": neo4j_ok,
            "stats": neo4j_stats,
        },
        "agents": list(AGENT_METADATA.values()),
    }
    _status_cache["timestamp"] = now
    _status_cache["data"] = data
    return data


@app.post("/api/chat")
async def chat_with_agent(req: ChatRequest) -> dict[str, Any]:
    """Gửi câu hỏi tới RLRootAgent, thu thập thông tin định tuyến, tool calls và phản hồi."""
    message = req.message.strip()
    if not message:
        raise HTTPException(status_code=400, detail="Vui lòng nhập nội dung câu hỏi.")

    session_id = req.session_id or f"session_{uuid.uuid4().hex[:12]}"
    start_time = time.perf_counter()

    # Đảm bảo session tồn tại trong InMemorySessionService
    existing_session = await runner.session_service.get_session(
        app_name=APP_NAME,
        user_id=DEFAULT_USER_ID,
        session_id=session_id,
    )
    if existing_session is None:
        await runner.session_service.create_session(
            app_name=APP_NAME,
            user_id=DEFAULT_USER_ID,
            session_id=session_id,
        )

    router_info = _compute_router_details(message)

    agent_messages: list[dict[str, Any]] = []
    tool_traces: list[dict[str, Any]] = []

    user_content = types.Content(
        role="user",
        parts=[types.Part(text=message)],
    )

    try:
        async for event in runner.run_async(
            user_id=DEFAULT_USER_ID,
            session_id=session_id,
            new_message=user_content,
        ):
            author = getattr(event, "author", "root_medical_router") or "root_medical_router"
            content = getattr(event, "content", None)
            if not content or not getattr(content, "parts", None):
                continue

            for part in content.parts:
                # 1. Kiểm tra lượt gọi hàm (Function Call)
                fc = getattr(part, "function_call", None)
                if fc is not None:
                    tool_traces.append(
                        {
                            "type": "call",
                            "author": author,
                            "author_label": AGENT_METADATA.get(author, {}).get("label", author),
                            "tool_name": getattr(fc, "name", "unknown_tool"),
                            "args": dict(getattr(fc, "args", {}) or {}),
                        }
                    )

                # 2. Kiểm tra kết quả trả về từ hàm (Function Response)
                fr = getattr(part, "function_response", None)
                if fr is not None:
                    resp_obj = getattr(fr, "response", {})
                    tool_traces.append(
                        {
                            "type": "response",
                            "author": author,
                            "author_label": AGENT_METADATA.get(author, {}).get("label", author),
                            "tool_name": getattr(fr, "name", "unknown_tool"),
                            "summary": _summarize_tool_result(resp_obj),
                        }
                    )

                # 3. Kiểm tra văn bản phản hồi của Agent
                txt = getattr(part, "text", None)
                if txt and txt.strip():
                    meta = AGENT_METADATA.get(
                        author,
                        {
                            "label": author,
                            "role": "Trợ lý AI",
                            "color": "teal",
                            "badge_bg": "#F0FDFA",
                            "badge_text": "#0D9488",
                        },
                    )
                    if agent_messages and agent_messages[-1]["author"] == author:
                        agent_messages[-1]["text"] += "\n" + txt.strip()
                    else:
                        agent_messages.append(
                            {
                                "author": author,
                                "label": meta["label"],
                                "role": meta["role"],
                                "color": meta["color"],
                                "badge_bg": meta["badge_bg"],
                                "badge_text": meta["badge_text"],
                                "text": txt.strip(),
                            }
                        )
    except Exception as exc:
        elapsed_ms = round((time.perf_counter() - start_time) * 1000)
        return {
            "session_id": session_id,
            "elapsed_ms": elapsed_ms,
            "router": router_info,
            "tool_traces": tool_traces,
            "agent_messages": [
                {
                    "author": "root_medical_router",
                    "label": "Thông báo Hệ thống",
                    "role": "Cảnh báo kết nối",
                    "color": "amber",
                    "badge_bg": "#FEF3C7",
                    "badge_text": "#D97706",
                    "text": (
                        f"RL Router đã định tuyến thành công sang hành động **`{router_info['action']}`**, "
                        f"nhưng quá trình gọi mô hình ngôn ngữ/Neo4j gặp gián đoạn tạm thời:\n\n"
                        f"`{str(exc)}`\n\nVui lòng thử lại sau ít giây."
                    ),
                }
            ],
            "combined_reply": f"Đã xảy ra lỗi tạm thời khi xử lý: {exc}",
        }

    elapsed_ms = round((time.perf_counter() - start_time) * 1000)

    if not agent_messages:
        agent_messages.append(
            {
                "author": "root_medical_router",
                "label": "RL Medical Router",
                "role": "Điều phối viên",
                "color": "indigo",
                "badge_bg": "#EEF2FF",
                "badge_text": "#4F46E5",
                "text": "Hệ thống đã ghi nhận yêu cầu nhưng chưa nhận được phản hồi văn bản từ chuyên gia con.",
            }
        )

    combined_reply = "\n\n---\n\n".join(
        f"**{msg['label']}**:\n{msg['text']}" if len(agent_messages) > 1 else msg["text"]
        for msg in agent_messages
    )

    return {
        "session_id": session_id,
        "elapsed_ms": elapsed_ms,
        "router": router_info,
        "tool_traces": tool_traces,
        "agent_messages": agent_messages,
        "combined_reply": combined_reply,
    }


@app.post("/api/predict")
async def predict_diabetes_risk(req: PredictRequest) -> dict[str, Any]:
    """Chạy trực tiếp mô hình Machine Learning dự đoán nguy cơ tiểu đường từ 8 chỉ số."""
    result = classify_diabetes(
        gender=req.gender,
        age=req.age,
        hypertension=req.hypertension,
        heart_disease=req.heart_disease,
        smoking_history=req.smoking_history,
        bmi=req.bmi,
        HbA1c_level=req.HbA1c_level,
        blood_glucose_level=req.blood_glucose_level,
    )

    # Phân tích nhanh các chỉ số sinh hiệu theo ngưỡng tham chiếu y khoa để hiển thị trực quan
    indicators_eval = []

    # BMI
    if req.bmi < 18.5:
        bmi_status, bmi_level = "Thiếu cân (< 18.5)", "warning"
    elif req.bmi < 23.0:
        bmi_status, bmi_level = "Bình thường (18.5 - 22.9)", "good"
    elif req.bmi < 25.0:
        bmi_status, bmi_level = "Thừa cân (23.0 - 24.9)", "warning"
    else:
        bmi_status, bmi_level = "Béo phì (≥ 25.0)", "danger"
    indicators_eval.append({"name": "BMI", "value": f"{req.bmi} kg/m²", "status": bmi_status, "level": bmi_level})

    # HbA1c
    if req.HbA1c_level < 5.7:
        hba1c_status, hba1c_level = "Bình thường (< 5.7%)", "good"
    elif req.HbA1c_level < 6.5:
        hba1c_status, hba1c_level = "Tiền tiểu đường (5.7% - 6.4%)", "warning"
    else:
        hba1c_status, hba1c_level = "Ngưỡng tiểu đường (≥ 6.5%)", "danger"
    indicators_eval.append({"name": "HbA1c", "value": f"{req.HbA1c_level}%", "status": hba1c_status, "level": hba1c_level})

    # Đường huyết
    if req.blood_glucose_level < 100:
        glu_status, glu_level = "Bình thường (< 100 mg/dL)", "good"
    elif req.blood_glucose_level < 126:
        glu_status, glu_level = "Tiền tiểu đường (100 - 125 mg/dL)", "warning"
    else:
        glu_status, glu_level = "Đường huyết cao (≥ 126 mg/dL)", "danger"
    indicators_eval.append(
        {"name": "Đường huyết", "value": f"{req.blood_glucose_level} mg/dL", "status": glu_status, "level": glu_level}
    )

    gender_vi = "Nam" if req.gender == "Male" else ("Nữ" if req.gender == "Female" else "Khác")
    hyp_vi = "Có (1)" if req.hypertension == 1 else "Không (0)"
    heart_vi = "Có (1)" if req.heart_disease == 1 else "Không (0)"

    suggested_chat_prompt = (
        f"Dự đoán nguy cơ mắc bệnh tiểu đường và tư vấn chế độ dinh dưỡng cho tôi với 8 chỉ số sau: "
        f"Giới tính {gender_vi} ({req.gender}), Tuổi {int(req.age)}, "
        f"Tăng huyết áp: {hyp_vi}, Bệnh tim: {heart_vi}, "
        f"Tiền sử hút thuốc: {req.smoking_history}, BMI: {req.bmi}, "
        f"HbA1c: {req.HbA1c_level}, Đường huyết (blood glucose): {req.blood_glucose_level}."
    )

    return {
        "prediction": result,
        "indicators_evaluation": indicators_eval,
        "suggested_chat_prompt": suggested_chat_prompt,
    }


STATIC_DIR.mkdir(parents=True, exist_ok=True)
app.mount("/ui_assets", StaticFiles(directory=str(STATIC_DIR)), name="ui_assets")


@app.get("/")
async def serve_index():
    """Trả về giao diện chính của hệ thống Trợ lý Y tế Tiểu đường."""
    index_file = STATIC_DIR / "dashboard.html"
    if not index_file.exists():
        raise HTTPException(status_code=404, detail="Chưa tìm thấy file giao diện medical_core/ui_assets/dashboard.html")
    return FileResponse(index_file)
