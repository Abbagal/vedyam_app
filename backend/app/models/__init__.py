"""SQLModel tables for Sastra LLM.

Content hierarchy:  Stream -> Course -> Lesson -> LessonBlock
Assessment:         Course -> QuizQuestion (grouped by `block_index`)
User state:         User, LessonProgress, SadhanaActivity, SadhanaLog, Friendship
"""
from datetime import date, datetime, timezone
from enum import Enum
from typing import Optional

from sqlalchemy import Column
from sqlalchemy import JSON as SA_JSON
from sqlmodel import Field, Relationship, SQLModel


def _utcnow() -> datetime:
    return datetime.now(timezone.utc)


# --------------------------------------------------------------------------- #
# Enums
# --------------------------------------------------------------------------- #
class ProgressStatus(str, Enum):
    locked = "locked"
    available = "available"
    completed = "completed"


class BlockType(str, Enum):
    story = "story"
    explanation = "explanation"
    visual = "visual"
    interaction = "interaction"


class QuestionType(str, Enum):
    mcq = "mcq"
    image = "image"
    scenario = "scenario"


class SadhanaType(str, Enum):
    chanting = "chanting"
    meditation = "meditation"
    reflection = "reflection"


# --------------------------------------------------------------------------- #
# Users
# --------------------------------------------------------------------------- #
class User(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    email: str = Field(index=True, unique=True)
    name: str
    age: Optional[int] = None
    hashed_password: str

    xp: int = 0
    streak_count: int = 0
    last_active_date: Optional[date] = None
    created_at: datetime = Field(default_factory=_utcnow)

    progress: list["LessonProgress"] = Relationship(back_populates="user")
    sadhana_logs: list["SadhanaLog"] = Relationship(back_populates="user")


# --------------------------------------------------------------------------- #
# Content
# --------------------------------------------------------------------------- #
class Stream(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    slug: str = Field(index=True, unique=True)
    title: str
    description: str = ""
    icon: str = ""          # emoji / asset key
    color: str = "#FF9933"  # hex for theming
    order: int = 0

    courses: list["Course"] = Relationship(back_populates="stream")


class Course(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    stream_id: int = Field(foreign_key="stream.id", index=True)
    slug: str = Field(index=True)
    title: str
    theme: str = ""
    description: str = ""
    order: int = 0

    stream: Optional[Stream] = Relationship(back_populates="courses")
    lessons: list["Lesson"] = Relationship(back_populates="course")
    questions: list["QuizQuestion"] = Relationship(back_populates="course")


class Lesson(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    course_id: int = Field(foreign_key="course.id", index=True)
    title: str
    order: int = 0
    # block_index groups lessons into unlockable bundles (0,1,2...).
    # After completing a block + its quiz, the next block unlocks.
    block_index: int = 0
    xp_reward: int = 10

    course: Optional[Course] = Relationship(back_populates="lessons")
    blocks: list["LessonBlock"] = Relationship(back_populates="lesson")


class LessonBlock(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    lesson_id: int = Field(foreign_key="lesson.id", index=True)
    order: int = 0
    type: BlockType = Field(default=BlockType.explanation)
    title: str = ""
    body: str = ""          # narrative / explanation text
    media_url: str = ""     # illustration / audio
    # Free-form payload for interaction blocks (choices, prompts, etc.)
    data: Optional[dict] = Field(default=None, sa_column=Column(SA_JSON))

    lesson: Optional[Lesson] = Relationship(back_populates="blocks")


class QuizQuestion(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    course_id: int = Field(foreign_key="course.id", index=True)
    block_index: int = 0    # which lesson-bundle this quiz gates
    order: int = 0
    type: QuestionType = Field(default=QuestionType.mcq)
    prompt: str = ""
    image_url: str = ""
    options: list = Field(default_factory=list, sa_column=Column(SA_JSON))
    correct_index: int = 0
    explanation: str = ""

    course: Optional[Course] = Relationship(back_populates="questions")


# --------------------------------------------------------------------------- #
# Progress
# --------------------------------------------------------------------------- #
class LessonProgress(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    user_id: int = Field(foreign_key="user.id", index=True)
    lesson_id: int = Field(foreign_key="lesson.id", index=True)
    status: ProgressStatus = Field(default=ProgressStatus.available)
    score: int = 0
    completed_at: Optional[datetime] = None

    user: Optional[User] = Relationship(back_populates="progress")


# --------------------------------------------------------------------------- #
# Sadhana
# --------------------------------------------------------------------------- #
class SadhanaActivity(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    slug: str = Field(index=True, unique=True)
    type: SadhanaType = Field(default=SadhanaType.reflection)
    title: str
    description: str = ""
    duration_minutes: int = 3
    audio_url: str = ""
    points: int = 5


class SadhanaLog(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    user_id: int = Field(foreign_key="user.id", index=True)
    activity_id: int = Field(foreign_key="sadhanaactivity.id", index=True)
    done_on: date = Field(default_factory=lambda: _utcnow().date(), index=True)
    points: int = 0

    user: Optional[User] = Relationship(back_populates="sadhana_logs")


class Friendship(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    user_id: int = Field(foreign_key="user.id", index=True)
    friend_id: int = Field(foreign_key="user.id", index=True)
    approved: bool = False  # parent-approved
    created_at: datetime = Field(default_factory=_utcnow)
