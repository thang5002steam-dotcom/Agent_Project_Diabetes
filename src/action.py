from enum import IntEnum


class RouterAction(IntEnum):
    NO_TOOL = 0
    SEARCH_DISEASE = 1
    LOOKUP_MEDICATION = 2
    PREDICT = 3
    PREDICT_SEARCH = 4
    PREDICT_MEDICATION = 5
    SEARCH_MEDICATION = 6
    ALL = 7
    ASK_CLARIFY = 8


ACTION_AGENT_MAP = {
    RouterAction.NO_TOOL: [],
    RouterAction.SEARCH_DISEASE: ["diabetes_information_agent"],
    RouterAction.LOOKUP_MEDICATION: ["drug_recommendation_agent"],
    RouterAction.PREDICT: ["diabetes_classifier_agent"],
    RouterAction.PREDICT_SEARCH: [
        "diabetes_classifier_agent",
        "diabetes_information_agent",
    ],
    RouterAction.PREDICT_MEDICATION: [
        "diabetes_classifier_agent",
        "drug_recommendation_agent",
    ],
    RouterAction.SEARCH_MEDICATION: [
        "diabetes_information_agent",
        "drug_recommendation_agent",
    ],
    RouterAction.ALL: [
        "diabetes_classifier_agent",
        "diabetes_information_agent",
        "drug_recommendation_agent",
    ],
    RouterAction.ASK_CLARIFY: [],
}
