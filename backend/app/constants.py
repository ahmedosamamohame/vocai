from typing import Literal

Language = Literal["ar", "en"]
FeedbackType = Literal["complaint", "suggestion", "praise", "question"]
FeedbackStatus = Literal["new", "in_progress", "resolved", "closed"]

MAX_TEXT_LENGTH = 2000
