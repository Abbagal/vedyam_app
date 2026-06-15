from typing import Optional

from pydantic import BaseModel, EmailStr


# ----- Auth ----- #
class RegisterIn(BaseModel):
    email: EmailStr
    name: str
    password: str
    age: Optional[int] = None


class LoginIn(BaseModel):
    email: EmailStr
    password: str


class TokenOut(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"


class RefreshIn(BaseModel):
    refresh_token: str


class UserOut(BaseModel):
    id: int
    email: EmailStr
    name: str
    age: Optional[int] = None
    xp: int
    streak_count: int


# ----- Content ----- #
class StreamOut(BaseModel):
    id: int
    slug: str
    title: str
    description: str
    icon: str
    color: str
    order: int


class CourseOut(BaseModel):
    id: int
    stream_id: int
    slug: str
    title: str
    theme: str
    description: str
    order: int
    lesson_count: int = 0
    completed_count: int = 0


class BlockOut(BaseModel):
    id: int
    order: int
    type: str
    title: str
    body: str
    media_url: str
    data: Optional[dict] = None


class LessonOut(BaseModel):
    id: int
    course_id: int
    title: str
    order: int
    block_index: int
    xp_reward: int
    status: str
    blocks: list[BlockOut] = []


# ----- Quiz ----- #
class QuestionOut(BaseModel):
    id: int
    type: str
    prompt: str
    image_url: str
    options: list


class QuizOut(BaseModel):
    course_id: int
    block_index: int
    questions: list[QuestionOut]


class QuizAnswer(BaseModel):
    question_id: int
    selected_index: int


class QuizSubmitIn(BaseModel):
    course_id: int
    block_index: int
    answers: list[QuizAnswer]


class QuestionResult(BaseModel):
    question_id: int
    correct: bool
    correct_index: int
    explanation: str


class QuizResultOut(BaseModel):
    score: int
    total: int
    passed: bool
    xp_earned: int
    results: list[QuestionResult]
    unlocked_block_index: Optional[int] = None


# ----- Progress ----- #
class CompleteLessonOut(BaseModel):
    lesson_id: int
    xp_earned: int
    total_xp: int
    streak_count: int


# ----- Chat ----- #
class ChatMessage(BaseModel):
    role: str  # "user" | "assistant"
    content: str


class ChatIn(BaseModel):
    message: str
    history: list[ChatMessage] = []
    context: Optional[dict] = None  # lesson/course context for grounding


class ChatOut(BaseModel):
    reply: str
    suggestions: list[str] = []


# ----- Sadhana ----- #
class SadhanaActivityOut(BaseModel):
    id: int
    slug: str
    type: str
    title: str
    description: str
    duration_minutes: int
    audio_url: str
    points: int
    done_today: bool = False


class SadhanaCompleteIn(BaseModel):
    activity_id: int


class LeaderboardEntry(BaseModel):
    user_id: int
    name: str
    streak_count: int
    xp: int
