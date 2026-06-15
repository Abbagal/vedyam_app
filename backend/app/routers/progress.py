from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException
from sqlmodel import Session, select

from app.core.db import get_session
from app.core.deps import get_current_user
from app.models import Lesson, LessonProgress, ProgressStatus, User
from app.schemas import CompleteLessonOut
from app.services import award_xp, get_or_create_progress, touch_streak

router = APIRouter(prefix="/progress", tags=["progress"])


@router.post("/lessons/{lesson_id}/complete", response_model=CompleteLessonOut)
def complete_lesson(
    lesson_id: int,
    session: Session = Depends(get_session),
    user: User = Depends(get_current_user),
):
    lesson = session.get(Lesson, lesson_id)
    if not lesson:
        raise HTTPException(status_code=404, detail="Lesson not found")

    prog = get_or_create_progress(
        session, user.id, lesson_id, ProgressStatus.available
    )
    if prog.status == ProgressStatus.locked:
        raise HTTPException(status_code=403, detail="Lesson is locked")

    xp_earned = 0
    if prog.status != ProgressStatus.completed:
        prog.status = ProgressStatus.completed
        prog.completed_at = datetime.now(timezone.utc)
        session.add(prog)
        xp_earned = lesson.xp_reward
        award_xp(user, xp_earned)
        touch_streak(user)
        session.add(user)

    session.commit()
    session.refresh(user)
    return CompleteLessonOut(
        lesson_id=lesson_id,
        xp_earned=xp_earned,
        total_xp=user.xp,
        streak_count=user.streak_count,
    )
