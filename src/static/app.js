/**
 * DiaCare AI — Frontend Logic
 * Kết nối với RLRootAgent, 3 Sub-Agents (Vinmec KG, Drug KG, ML Classifier) và Bảng 8 Chỉ số Sức khỏe
 */

document.addEventListener("DOMContentLoaded", () => {
    let currentSessionId = `session_${Math.random().toString(36).substring(2, 11)}`;
    let lastSuggestedPrompt = "";

    // DOM Elements - Chat
    const chatScrollArea = document.getElementById("chatScrollArea");
    const welcomeBanner = document.getElementById("welcomeBanner");
    const messagesContainer = document.getElementById("messagesContainer");
    const chatForm = document.getElementById("chatForm");
    const chatInput = document.getElementById("chatInput");
    const btnSendChat = document.getElementById("btnSendChat");
    const btnResetChat = document.getElementById("btnResetChat");
    const btnInsertHealthMetrics = document.getElementById("btnInsertHealthMetrics");
    const welcomeFocusFormBtn = document.getElementById("welcomeFocusFormBtn");

    // DOM Elements - Status & Stats
    const neo4jStatusText = document.getElementById("neo4jStatusText");
    const statConcepts = document.getElementById("statConcepts");
    const statDrugs = document.getElementById("statDrugs");
    const statDiseases = document.getElementById("statDiseases");

    // DOM Elements - 8 Health Metrics Form
    const healthMetricsForm = document.getElementById("healthMetricsForm");
    const inputGender = document.getElementById("inputGender");
    const inputAge = document.getElementById("inputAge");
    const sliderAge = document.getElementById("sliderAge");
    const ageDisplay = document.getElementById("ageDisplay");
    const inputHypertension = document.getElementById("inputHypertension");
    const inputHeartDisease = document.getElementById("inputHeartDisease");
    const inputSmoking = document.getElementById("inputSmoking");
    const inputBmi = document.getElementById("inputBmi");
    const sliderBmi = document.getElementById("sliderBmi");
    const inputHba1c = document.getElementById("inputHba1c");
    const sliderHba1c = document.getElementById("sliderHba1c");
    const hba1cDisplay = document.getElementById("hba1cDisplay");
    const inputGlucose = document.getElementById("inputGlucose");
    const sliderGlucose = document.getElementById("sliderGlucose");
    const glucoseDisplay = document.getElementById("glucoseDisplay");

    // BMI Mini Calculator
    const btnToggleBmiCalc = document.getElementById("btnToggleBmiCalc");
    const bmiCalcBox = document.getElementById("bmiCalcBox");
    const calcHeightCm = document.getElementById("calcHeightCm");
    const calcWeightKg = document.getElementById("calcWeightKg");
    const btnApplyBmi = document.getElementById("btnApplyBmi");

    // Prediction Result Elements
    const predictionResultCard = document.getElementById("predictionResultCard");
    const predStatusBadge = document.getElementById("predStatusBadge");
    const predConfidenceText = document.getElementById("predConfidenceText");
    const probDiabeticPct = document.getElementById("probDiabeticPct");
    const probBarFill = document.getElementById("probBarFill");
    const predSummaryMsg = document.getElementById("predSummaryMsg");
    const indicatorsEvalList = document.getElementById("indicatorsEvalList");
    const btnSendMetricsToAgent = document.getElementById("btnSendMetricsToAgent");

    // Cấu hình Marked.js
    if (window.marked) {
        marked.setOptions({
            breaks: true,
            gfm: true,
        });
    }

    // ================= 1. KIỂM TRA TRẠNG THÁI HỆ THỐNG =================
    async function fetchSystemStatus() {
        try {
            const res = await fetch("/api/status");
            if (!res.ok) throw new Error("Status check failed");
            const data = await res.json();

            if (data.neo4j && data.neo4j.ready) {
                neo4jStatusText.innerHTML = `Neo4j GraphRAG: <strong>Đã kết nối</strong>`;
                statConcepts.textContent = data.neo4j.stats.diabetes_concepts || "190+";
                statDrugs.textContent = data.neo4j.stats.drugs || "450+";
                statDiseases.textContent = data.neo4j.stats.diseases || "120+";
            } else {
                neo4jStatusText.innerHTML = `Neo4j GraphRAG: <strong>Chế độ chờ</strong>`;
            }
        } catch (err) {
            neo4jStatusText.innerHTML = `Neo4j GraphRAG: <strong>Sẵn sàng</strong>`;
        }
    }

    // ================= 2. ĐỒNG BỘ THANH TRƯỢT & NÚT CHỌN 8 CHỈ SỐ =================
    function bindSegmentedControl(containerId, hiddenInput) {
        const container = document.getElementById(containerId);
        if (!container) return;
        const buttons = container.querySelectorAll(".seg-btn");
        buttons.forEach((btn) => {
            btn.addEventListener("click", () => {
                buttons.forEach((b) => b.classList.remove("active"));
                btn.classList.add("active");
                hiddenInput.value = btn.getAttribute("data-value");
            });
        });
    }

    bindSegmentedControl("genderSegment", inputGender);
    bindSegmentedControl("hypertensionSegment", inputHypertension);
    bindSegmentedControl("heartDiseaseSegment", inputHeartDisease);

    function setSegmentValue(containerId, hiddenInput, val) {
        hiddenInput.value = String(val);
        const container = document.getElementById(containerId);
        if (!container) return;
        container.querySelectorAll(".seg-btn").forEach((btn) => {
            btn.classList.toggle("active", btn.getAttribute("data-value") === String(val));
        });
    }

    // Đồng bộ Age
    sliderAge.addEventListener("input", () => {
        inputAge.value = sliderAge.value;
        ageDisplay.textContent = `${sliderAge.value} tuổi`;
    });
    inputAge.addEventListener("input", () => {
        sliderAge.value = inputAge.value || 45;
        ageDisplay.textContent = `${inputAge.value || 45} tuổi`;
    });

    // Đồng bộ BMI
    sliderBmi.addEventListener("input", () => {
        inputBmi.value = sliderBmi.value;
    });
    inputBmi.addEventListener("input", () => {
        sliderBmi.value = inputBmi.value || 24.5;
    });

    // Đồng bộ HbA1c
    sliderHba1c.addEventListener("input", () => {
        inputHba1c.value = sliderHba1c.value;
        hba1cDisplay.textContent = `${sliderHba1c.value}%`;
    });
    inputHba1c.addEventListener("input", () => {
        sliderHba1c.value = inputHba1c.value || 5.6;
        hba1cDisplay.textContent = `${inputHba1c.value || 5.6}%`;
    });

    // Đồng bộ Glucose
    sliderGlucose.addEventListener("input", () => {
        inputGlucose.value = sliderGlucose.value;
        glucoseDisplay.textContent = `${sliderGlucose.value} mg/dL`;
    });
    inputGlucose.addEventListener("input", () => {
        sliderGlucose.value = inputGlucose.value || 110;
        glucoseDisplay.textContent = `${inputGlucose.value || 110} mg/dL`;
    });

    // Công cụ tính nhanh BMI từ chiều cao & cân nặng
    btnToggleBmiCalc.addEventListener("click", () => {
        bmiCalcBox.classList.toggle("hidden");
    });

    btnApplyBmi.addEventListener("click", () => {
        const hMeters = parseFloat(calcHeightCm.value) / 100.0;
        const wKg = parseFloat(calcWeightKg.value);
        if (hMeters > 0.5 && wKg > 10) {
            const bmiVal = (wKg / (hMeters * hMeters)).toFixed(1);
            inputBmi.value = bmiVal;
            sliderBmi.value = bmiVal;
            bmiCalcBox.classList.add("hidden");
            runDirectPrediction();
        }
    });

    // ================= 3. ĐIỀN NHANH HỒ SƠ MẪU (PRESETS) =================
    const PRESETS = {
        healthy: {
            gender: "Female",
            age: 32,
            hypertension: 0,
            heart_disease: 0,
            smoking_history: "never",
            bmi: 21.4,
            HbA1c_level: 5.1,
            blood_glucose_level: 92,
        },
        prediabetes: {
            gender: "Male",
            age: 49,
            hypertension: 0,
            heart_disease: 0,
            smoking_history: "former",
            bmi: 25.8,
            HbA1c_level: 6.1,
            blood_glucose_level: 122,
        },
        highrisk: {
            gender: "Female",
            age: 61,
            hypertension: 1,
            heart_disease: 0,
            smoking_history: "current",
            bmi: 31.2,
            HbA1c_level: 7.4,
            blood_glucose_level: 185,
        },
    };

    document.querySelectorAll(".preset-btn").forEach((btn) => {
        btn.addEventListener("click", () => {
            const key = btn.getAttribute("data-preset");
            const p = PRESETS[key];
            if (!p) return;

            setSegmentValue("genderSegment", inputGender, p.gender);
            inputAge.value = p.age;
            sliderAge.value = p.age;
            ageDisplay.textContent = `${p.age} tuổi`;

            setSegmentValue("hypertensionSegment", inputHypertension, p.hypertension);
            setSegmentValue("heartDiseaseSegment", inputHeartDisease, p.heart_disease);
            inputSmoking.value = p.smoking_history;

            inputBmi.value = p.bmi;
            sliderBmi.value = p.bmi;

            inputHba1c.value = p.HbA1c_level;
            sliderHba1c.value = p.HbA1c_level;
            hba1cDisplay.textContent = `${p.HbA1c_level}%`;

            inputGlucose.value = p.blood_glucose_level;
            sliderGlucose.value = p.blood_glucose_level;
            glucoseDisplay.textContent = `${p.blood_glucose_level} mg/dL`;

            runDirectPrediction();
        });
    });

    // ================= 4. GỌI MODEL ML DỰ ĐOÁN TRỰC TIẾP (/api/predict) =================
    function getFormMetricsPayload() {
        return {
            gender: inputGender.value || "Female",
            age: parseFloat(inputAge.value) || 45.0,
            hypertension: parseInt(inputHypertension.value, 10) || 0,
            heart_disease: parseInt(inputHeartDisease.value, 10) || 0,
            smoking_history: inputSmoking.value || "never",
            bmi: parseFloat(inputBmi.value) || 24.5,
            HbA1c_level: parseFloat(inputHba1c.value) || 5.6,
            blood_glucose_level: parseFloat(inputGlucose.value) || 110.0,
        };
    }

    function buildPromptFromMetrics() {
        const m = getFormMetricsPayload();
        const genderVi = m.gender === "Male" ? "Nam" : m.gender === "Female" ? "Nữ" : "Khác";
        return (
            `Dự đoán nguy cơ mắc bệnh tiểu đường và tư vấn hướng chăm sóc sức khỏe cho tôi với 8 chỉ số: ` +
            `Giới tính: ${genderVi} (${m.gender}), Tuổi: ${m.age}, ` +
            `Tăng huyết áp: ${m.hypertension}, Bệnh tim: ${m.heart_disease}, ` +
            `Tiền sử hút thuốc: ${m.smoking_history}, BMI: ${m.bmi}, ` +
            `HbA1c: ${m.HbA1c_level}, Đường huyết (blood glucose): ${m.blood_glucose_level}.`
        );
    }

    async function runDirectPrediction() {
        const payload = getFormMetricsPayload();
        try {
            const res = await fetch("/api/predict", {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify(payload),
            });
            if (!res.ok) throw new Error("Prediction API error");
            const data = await res.json();
            const pred = data.prediction;
            lastSuggestedPrompt = data.suggested_chat_prompt || buildPromptFromMetrics();

            const probPct = Math.round((pred.probability_diabetic || 0) * 1000) / 10;
            predictionResultCard.classList.remove("result-safe", "result-danger");
            predictionResultCard.classList.add(pred.has_diabetes ? "result-danger" : "result-safe");

            predStatusBadge.textContent = pred.has_diabetes
                ? "NGUY CƠ CAO (Dương tính)"
                : "NGUY CƠ THẤP (Âm tính)";
            predConfidenceText.textContent = `Độ tự tin: ${pred.confidence_percentage}`;
            probDiabeticPct.textContent = `${probPct}%`;
            probBarFill.style.width = `${Math.min(100, Math.max(3, probPct))}%`;
            predSummaryMsg.textContent = pred.message;

            // Hiển thị đánh giá 3 chỉ số chính
            indicatorsEvalList.innerHTML = "";
            (data.indicators_evaluation || []).forEach((item) => {
                const row = document.createElement("div");
                row.className = "ind-eval-row";
                row.innerHTML = `
                    <span><strong>${item.name}:</strong> ${item.value}</span>
                    <span class="ind-eval-status ${item.level}">${item.status}</span>
                `;
                indicatorsEvalList.appendChild(row);
            });
        } catch (err) {
            predSummaryMsg.textContent = "Không thể kết nối tới bộ phân loại ML. Vui lòng thử lại.";
        }
    }

    healthMetricsForm.addEventListener("submit", (e) => {
        e.preventDefault();
        runDirectPrediction();
    });

    // Nút đính kèm hoặc gửi 8 chỉ số sang khung Chat
    btnInsertHealthMetrics.addEventListener("click", () => {
        const promptText = lastSuggestedPrompt || buildPromptFromMetrics();
        chatInput.value = promptText;
        autoResizeTextarea();
        chatInput.focus();
    });

    btnSendMetricsToAgent.addEventListener("click", () => {
        const promptText = lastSuggestedPrompt || buildPromptFromMetrics();
        sendChatMessage(promptText);
    });

    if (welcomeFocusFormBtn) {
        welcomeFocusFormBtn.addEventListener("click", () => {
            runDirectPrediction();
            inputBmi.focus();
        });
    }

    // ================= 5. XỬ LÝ KHUNG TRÒ CHUYỆN & HIỂN THỊ RL ROUTER TRACE =================
    function autoResizeTextarea() {
        chatInput.style.height = "auto";
        chatInput.style.height = `${Math.min(chatInput.scrollHeight, 120)}px`;
    }

    chatInput.addEventListener("input", autoResizeTextarea);
    chatInput.addEventListener("keydown", (e) => {
        if (e.key === "Enter" && !e.shiftKey) {
            e.preventDefault();
            chatForm.requestSubmit();
        }
    });

    function escapeHtml(str) {
        const div = document.createElement("div");
        div.textContent = str;
        return div.innerHTML;
    }

    function renderMarkdown(mdText) {
        if (window.marked) {
            return marked.parse(mdText || "");
        }
        return `<p>${escapeHtml(mdText || "").replace(/\n/g, "<br/>")}</p>`;
    }

    function appendUserBubble(text) {
        const row = document.createElement("div");
        row.className = "msg-row user-row";
        row.innerHTML = `<div class="user-bubble">${escapeHtml(text)}</div>`;
        messagesContainer.appendChild(row);
        scrollToBottom();
    }

    function appendLoadingBubble() {
        const row = document.createElement("div");
        row.className = "msg-row ai-row";
        row.innerHTML = `
            <div class="loading-card">
                <div class="pulse-spinner"></div>
                <div>
                    <strong>RL Medical Router đang định tuyến &amp; truy vấn chuyên gia...</strong>
                    <div style="font-size: 11.5px; color: #64748B;">Đang kết nối đồ thị tri thức Neo4j và mô hình AI</div>
                </div>
            </div>
        `;
        messagesContainer.appendChild(row);
        scrollToBottom();
        return row;
    }

    function appendAiResponse(data) {
        const row = document.createElement("div");
        row.className = "msg-row ai-row";

        const router = data.router || {};
        const agentsInfo = router.agents_info || [];
        const toolTraces = data.tool_traces || [];
        const agentMessages = data.agent_messages || [];
        const topQScores = router.top_q_scores || [];

        // 1. Tạo danh sách pill các Sub-Agent được RL Router kích hoạt
        let subAgentsHtml = "";
        if (agentsInfo.length > 0) {
            subAgentsHtml = agentsInfo
                .map(
                    (ag) => `
                    <span class="subagent-pill" style="background:${ag.badge_bg}; color:${ag.badge_text};">
                        ${escapeHtml(ag.label)}
                    </span>
                `
                )
                .join("");
        } else {
            const modeLabel =
                router.mode === "clarify"
                    ? "Yêu cầu bổ sung 8 chỉ số"
                    : "Phản hồi trực tiếp từ Router";
            subAgentsHtml = `<span class="subagent-pill" style="background:#F1F5F9; color:#475569;">${modeLabel}</span>`;
        }

        // 2. Tạo nội dung ngăn kéo kỹ thuật (Q-values + Tool Calls)
        const drawerId = `drawer_${Math.random().toString(36).substring(2, 9)}`;
        const qScoresHtml = topQScores
            .map(
                (q, idx) => `
                <span class="q-score-chip ${idx === 0 ? "top-choice" : ""}" title="${escapeHtml(q.description)}">
                    ${escapeHtml(q.action)}: ${q.score}
                </span>
            `
            )
            .join("");

        let toolTracesHtml = "";
        if (toolTraces.length > 0) {
            const items = toolTraces
                .map((t) => {
                    if (t.type === "call") {
                        const argsStr = JSON.stringify(t.args || {});
                        return `
                            <div class="tool-trace-item">
                                <span class="tool-name-tag">GỌI TOOL: ${escapeHtml(t.tool_name)}</span>
                                <span>Tham số: <code>${escapeHtml(argsStr)}</code></span>
                            </div>
                        `;
                    }
                    return `
                        <div class="tool-trace-item">
                            <span class="tool-name-tag">KẾT QUẢ: ${escapeHtml(t.tool_name)}</span>
                            <span>${escapeHtml(t.summary || "")}</span>
                        </div>
                    `;
                })
                .join("");
            toolTracesHtml = `<div class="tool-trace-list">${items}</div>`;
        } else {
            toolTracesHtml = `<div style="color:#64748B; font-size:11.5px;">Không phát sinh lệnh gọi Tool bên ngoài (Chế độ: <strong>${escapeHtml(router.mode || "direct")}</strong>).</div>`;
        }

        // 3. Tạo nội dung trả lời của từng Sub-Agent
        const sectionsHtml = agentMessages
            .map(
                (msg) => `
                <div class="agent-response-section">
                    <div class="agent-section-header">
                        <span class="agent-author-badge" style="background:${msg.badge_bg}; color:${msg.badge_text};">
                            ${escapeHtml(msg.label)}
                        </span>
                        <span class="agent-role-subtitle">${escapeHtml(msg.role || "")}</span>
                    </div>
                    <div class="markdown-body">
                        ${renderMarkdown(msg.text)}
                    </div>
                </div>
            `
            )
            .join("");

        const toolCount = toolTraces.filter((t) => t.type === "call").length;

        row.innerHTML = `
            <div class="ai-response-wrapper">
                <div class="router-trace-bar">
                    <div class="router-left-info">
                        <span class="router-pill" title="${escapeHtml(router.action_description || "")}">
                            <span>RL Router:</span>
                            <span class="router-action-code">${escapeHtml(router.action || "ROUTE")}</span>
                        </span>
                        <span class="router-arrow">&rarr;</span>
                        ${subAgentsHtml}
                    </div>
                    <div class="router-right-meta">
                        <span class="elapsed-badge">${data.elapsed_ms || 0} ms</span>
                        <button type="button" class="btn-toggle-trace" data-target="${drawerId}">
                            Chi tiết Kỹ thuật (${toolCount} Tool)
                        </button>
                    </div>
                </div>

                <div class="technical-drawer hidden" id="${drawerId}">
                    <div>
                        <strong>Điểm Q-Value định tuyến (Top Actions):</strong>
                        <div class="q-scores-row" style="margin-top:5px;">
                            ${qScoresHtml || "<span>Không có dữ liệu Q-value</span>"}
                        </div>
                    </div>
                    <div>
                        <strong>Nhật ký truy vấn Neo4j GraphRAG &amp; ML Model:</strong>
                        <div style="margin-top:5px;">${toolTracesHtml}</div>
                    </div>
                </div>

                <div class="agent-sections-list">
                    ${sectionsHtml}
                </div>
            </div>
        `;

        messagesContainer.appendChild(row);

        const toggleBtn = row.querySelector(".btn-toggle-trace");
        if (toggleBtn) {
            toggleBtn.addEventListener("click", () => {
                const drawer = document.getElementById(drawerId);
                if (drawer) drawer.classList.toggle("hidden");
            });
        }

        scrollToBottom();
    }

    function scrollToBottom() {
        chatScrollArea.scrollTo({
            top: chatScrollArea.scrollHeight,
            behavior: "smooth",
        });
    }

    async function sendChatMessage(messageText) {
        const cleanMsg = (messageText || "").trim();
        if (!cleanMsg) return;

        // Thu gọn welcome banner sau tin nhắn đầu tiên để không chiếm diện tích
        if (welcomeBanner) {
            welcomeBanner.style.display = "none";
        }

        appendUserBubble(cleanMsg);
        chatInput.value = "";
        autoResizeTextarea();
        btnSendChat.disabled = true;

        const loadingRow = appendLoadingBubble();

        try {
            const res = await fetch("/api/chat", {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({
                    message: cleanMsg,
                    session_id: currentSessionId,
                }),
            });

            loadingRow.remove();

            if (!res.ok) {
                throw new Error(`HTTP ${res.status}`);
            }

            const data = await res.json();
            if (data.session_id) {
                currentSessionId = data.session_id;
            }
            appendAiResponse(data);
        } catch (err) {
            loadingRow.remove();
            appendAiResponse({
                elapsed_ms: 0,
                router: {
                    action: "ERROR",
                    mode: "error",
                    agents_info: [],
                },
                tool_traces: [],
                agent_messages: [
                    {
                        label: "Thông báo Hệ thống",
                        role: "Lỗi kết nối",
                        badge_bg: "#FEE2E2",
                        badge_text: "#DC2626",
                        text: `Không thể gửi yêu cầu tới máy chủ Agent (${err.message}). Vui lòng kiểm tra lại kết nối.`,
                    },
                ],
            });
        } finally {
            btnSendChat.disabled = false;
            chatInput.focus();
        }
    }

    chatForm.addEventListener("submit", (e) => {
        e.preventDefault();
        sendChatMessage(chatInput.value);
    });

    // Gắn sự kiện cho tất cả các nút gợi ý câu hỏi 1-Click
    document.querySelectorAll("[data-prompt]").forEach((btn) => {
        btn.addEventListener("click", () => {
            const promptText = btn.getAttribute("data-prompt");
            if (promptText) {
                sendChatMessage(promptText);
            }
        });
    });

    // Nút làm mới phiên tư vấn
    btnResetChat.addEventListener("click", () => {
        currentSessionId = `session_${Math.random().toString(36).substring(2, 11)}`;
        messagesContainer.innerHTML = "";
        if (welcomeBanner) {
            welcomeBanner.style.display = "block";
        }
    });

    // Khởi tạo trạng thái ban đầu
    fetchSystemStatus();
    runDirectPrediction();
});

