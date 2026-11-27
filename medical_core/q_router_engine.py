from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
import re
from typing import AsyncGenerator, Sequence

import joblib
from google.adk.agents import BaseAgent
from google.adk.agents.invocation_context import InvocationContext
from google.adk.events import Event
from google.genai import types
from pydantic import PrivateAttr

from medical_core.routing_actions import ACTION_AGENT_MAP, RouterAction

CLARIFY_MESSAGE = (
    "Để dự đoán nguy cơ mắc bệnh tiểu đường chính xác, vui lòng cung cấp đầy đủ 8 chỉ số sau:\n"
    "- Giới tính (Nam/Nữ)\n"
    "- Tuổi\n"
    "- Tăng huyết áp (Có/Không hoặc 1/0)\n"
    "- Bệnh tim (Có/Không hoặc 1/0)\n"
    "- Tiền sử hút thuốc (never, former, current, ...)\n"
    "- BMI\n"
    "- HbA1c\n"
    "- Glucose máu"
)

DIRECT_MESSAGE = (
    "Xin chào! Tôi là trợ lý y tế hỗ trợ về bệnh tiểu đường. "
    "Bạn có thể hỏi tôi về:\n"
    "1. Kiến thức bệnh học, triệu chứng, biến chứng, dinh dưỡng và lối sống.\n"
    "2. Thông tin thuốc điều trị bệnh tiểu đường.\n"
    "3. Dự đoán nguy cơ mắc bệnh tiểu đường (khi cung cấp đủ 8 chỉ số sức khỏe)."
)


@dataclass(frozen=True)
class RouteDecision:
    action: RouterAction
    agents: list[str]
    mode: str


class RLRouter:
    """Text-based RL router backed by rl_router_text.joblib and src.action."""

    def __init__(self, model_path: Path | str) -> None:
        bundle = joblib.load(model_path)
        self._vectorizer = bundle["vectorizer"]
        self._q_model = bundle["q_model"]
        self._actions: list[str] = bundle["actions"]

    def route(self, question: str, context: str = "") -> RouteDecision:
        vec = self._vectorizer.transform([f"{question} {context}".strip()])
        action_name = self._actions[int(self._q_model.predict(vec)[0].argmax())]
        action = RouterAction[action_name]
        # A request about medication does not need the eight prediction inputs.
        # The text model sometimes mistakes short Vietnamese drug questions for
        # an incomplete prediction request, so correct that specific case.
        normalized = question.casefold()
        asks_about_medication = bool(
            re.search(r"\b(thuốc|thuoc|drug|medication)\b", normalized)
        )
        asks_for_prediction = bool(
            re.search(r"dự đoán|du doan|nguy cơ|nguy co|phân loại|phan loai", normalized)
        )
        if action == RouterAction.ASK_CLARIFY and asks_about_medication and not asks_for_prediction:
            action = RouterAction.LOOKUP_MEDICATION
        agents = list(ACTION_AGENT_MAP[action])
        mode = (
            "clarify"
            if action == RouterAction.ASK_CLARIFY
            else "direct"
            if action == RouterAction.NO_TOOL
            else "execute"
        )
        return RouteDecision(action=action, agents=agents, mode=mode)


def _extract_user_text(ctx: InvocationContext) -> str:
    if ctx.user_content and ctx.user_content.parts:
        return " ".join(
            part.text for part in ctx.user_content.parts if getattr(part, "text", None)
        ).strip()
    return ""


class RLRootAgent(BaseAgent):
    """ADK root agent that routes requests using an RLRouter instead of an LLM."""

    _router: RLRouter = PrivateAttr()

    def __init__(
        self,
        name: str,
        description: str,
        router: RLRouter,
        sub_agents: Sequence[BaseAgent],
    ) -> None:
        super().__init__(
            name=name,
            description=description,
            sub_agents=list(sub_agents),
        )
        self._router = router

    @property
    def router(self) -> RLRouter:
        return self._router

    async def _run_async_impl(
        self, ctx: InvocationContext
    ) -> AsyncGenerator[Event, None]:
        question = _extract_user_text(ctx)
        decision = self._router.route(question)

        if decision.mode == "clarify":
            yield Event(
                author=self.name,
                content=types.Content(
                    role="model", parts=[types.Part(text=CLARIFY_MESSAGE)]
                ),
            )
            return

        if decision.mode == "direct":
            yield Event(
                author=self.name,
                content=types.Content(
                    role="model", parts=[types.Part(text=DIRECT_MESSAGE)]
                ),
            )
            return

        agent_map = {agent.name: agent for agent in self.sub_agents}
        for agent_name in decision.agents:
            sub_agent = agent_map.get(agent_name)
            if sub_agent is None:
                continue
            async for event in sub_agent.run_async(ctx):
                yield event
