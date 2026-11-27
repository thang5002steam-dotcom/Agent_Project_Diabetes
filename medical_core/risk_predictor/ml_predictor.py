from pathlib import Path
from typing import Optional
import pandas as pd
import joblib

# Đường dẫn đến file mô hình đã huấn luyện trong thư mục risk_classification_lab
MODEL_PATH = Path(__file__).resolve().parent.parent.parent / "risk_classification_lab" / "risk_classifier_model.joblib"

_model = None

def get_classifier():
    """Tải mô hình joblib từ ổ đĩa (cache singleton)."""
    global _model
    if _model is None:
        if not MODEL_PATH.exists():
            raise FileNotFoundError(f"Không tìm thấy file mô hình tại {MODEL_PATH}")
        _model = joblib.load(MODEL_PATH)
    return _model

def _get_numeric_defaults(model) -> dict[str, float]:
    """Lấy giá trị trung bình (mean_) từ StandardScaler để điền cho các chỉ số bị thiếu."""
    scaler = model.named_steps["preprocessor"].named_transformers_["num"]
    cols = ["age", "bmi", "HbA1c_level", "blood_glucose_level"]
    return dict(zip(cols, map(float, scaler.mean_)))


def classify_diabetes(
    gender: Optional[str] = None,
    age: Optional[float] = None,
    hypertension: Optional[int] = None,
    heart_disease: Optional[int] = None,
    smoking_history: Optional[str] = None,
    bmi: Optional[float] = None,
    HbA1c_level: Optional[float] = None,
    blood_glucose_level: Optional[float] = None,
) -> dict:
    """
    Dự đoán nguy cơ mắc bệnh tiểu đường dựa trên các chỉ số sức khỏe của bệnh nhân kèm độ tự tin (xác suất).
    Các chỉ số bị thiếu sẽ được điền bằng giá trị trung bình (mean_) của mô hình.

    Args:
        gender: Giới tính của bệnh nhân ('Male', 'Female', hoặc 'Other').
        age: Độ tuổi của bệnh nhân (ví dụ: 45.0, 55.0).
        hypertension: Có tiền sử tăng huyết áp hay không (0: Không, 1: Có).
        heart_disease: Có tiền sử bệnh tim hay không (0: Không, 1: Có).
        smoking_history: Tiền sử hút thuốc ('never', 'current', 'former', 'ever', 'not current', 'No Info').
        bmi: Chỉ số khối cơ thể Body Mass Index (ví dụ: 25.4, 28.5).
        HbA1c_level: Chỉ số mức đường huyết trung bình HbA1c (ví dụ: 5.7, 6.8, 7.5).
        blood_glucose_level: Mức đường huyết lúc đo (ví dụ: 100, 140, 180).

    Returns:
        dict: Kết quả dự đoán có mắc tiểu đường không, nhãn phân loại, độ tự tin (%) và đánh giá chi tiết.
    """
    model = get_classifier()
    defaults = _get_numeric_defaults(model)

    input_data = pd.DataFrame([{
        "gender": str(gender if gender is not None else "Other"),
        "age": float(age if age is not None else defaults["age"]),
        "hypertension": int(hypertension if hypertension is not None else 0),
        "heart_disease": int(heart_disease if heart_disease is not None else 0),
        "smoking_history": str(smoking_history if smoking_history is not None else "No Info"),
        "bmi": float(bmi if bmi is not None else defaults["bmi"]),
        "HbA1c_level": float(HbA1c_level if HbA1c_level is not None else defaults["HbA1c_level"]),
        "blood_glucose_level": float(
            blood_glucose_level if blood_glucose_level is not None else defaults["blood_glucose_level"]
        ),
    }])

    # Dự đoán nhãn (0: không bệnh, 1: có bệnh)
    prediction = int(model.predict(input_data)[0])
    
    # Dự đoán xác suất cho từng lớp
    probabilities = model.predict_proba(input_data)[0]
    prob_no_diabetes = float(probabilities[0])
    prob_diabetes = float(probabilities[1])

    is_diabetic = (prediction == 1)
    confidence = prob_diabetes if is_diabetic else prob_no_diabetes
    confidence_pct = round(confidence * 100, 2)

    return {
        "has_diabetes": is_diabetic,
        "prediction_label": "Mắc tiểu đường (Positive)" if is_diabetic else "Không mắc tiểu đường (Negative)",
        "prediction_code": prediction,
        "confidence_percentage": f"{confidence_pct}%",
        "probability_diabetic": round(prob_diabetes, 4),
        "probability_non_diabetic": round(prob_no_diabetes, 4),
        "message": (
            f"Mô hình phân loại kết luận: {'CÓ nguy cơ mắc tiểu đường' if is_diabetic else 'KHÔNG mắc tiểu đường'} "
            f"với độ tự tin là {confidence_pct}%."
        )
    }
