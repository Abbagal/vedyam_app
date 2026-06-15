"""Shared business logic: streaks, XP, and lesson unlocking."""
from datetime import date, timedelta

from sqlmodel import Session, select

from app.models import Lesson, LessonProgress, ProgressStatus, User

PASS_RATIO = 0.6  # 60% correct to pass a quiz


def touch_streak(user: User) -> None:
    """Update the user's daily streak based on today's activity."""
    today = date.today()
    if user.last_active_date == today:
        return
    if user.last_active_date == today - timedelta(days=1):
        user.streak_count += 1
    else:
        user.streak_count = 1
    user.last_active_date = today


def award_xp(user: User, amount: int) -> None:
    user.xp += amount


def get_or_create_progress(
    session: Session, user_id: int, lesson_id: int, default_status: ProgressStatus
) -> LessonProgress:
    prog = session.exec(
        select(LessonProgress).where(
            LessonProgress.user_id == user_id,
            LessonProgress.lesson_id == lesson_id,
        )
    ).first()
    if prog is None:
        prog = LessonProgress(
            user_id=user_id, lesson_id=lesson_id, status=default_status
        )
        session.add(prog)
    return prog


def ensure_course_progress_seeded(
    session: Session, user_id: int, course_id: int
) -> None:
    """Make sure block 0 lessons are 'available' and later blocks 'locked'."""
    lessons = session.exec(
        select(Lesson).where(Lesson.course_id == course_id).order_by(Lesson.order)
    ).all()
    for lesson in lessons:
        existing = session.exec(
            select(LessonProgress).where(
                LessonProgress.user_id == user_id,
                LessonProgress.lesson_id == lesson.id,
            )
        ).first()
        if existing:
            continue
        status = (
            ProgressStatus.available
            if lesson.block_index == 0
            else ProgressStatus.locked
        )
        session.add(
            LessonProgress(user_id=user_id, lesson_id=lesson.id, status=status)
        )


def unlock_next_block(
    session: Session, user_id: int, course_id: int, completed_block: int
) -> int | None:
    """Unlock lessons in the next block. Returns the unlocked block index."""
    next_block = completed_block + 1
    lessons = session.exec(
        select(Lesson).where(
            Lesson.course_id == course_id,
            Lesson.block_index == next_block,
        )
    ).all()
    if not lessons:
        return None
    for lesson in lessons:
        prog = get_or_create_progress(
            session, user_id, lesson.id, ProgressStatus.locked
        )
        if prog.status == ProgressStatus.locked:
            prog.status = ProgressStatus.available
            session.add(prog)
    return next_block


def block_lessons_completed(
    session: Session, user_id: int, course_id: int, block_index: int
) -> bool:
    """True if every lesson in the block is completed."""
    lessons = session.exec(
        select(Lesson).where(
            Lesson.course_id == course_id,
            Lesson.block_index == block_index,
        )
    ).all()
    if not lessons:
        return False
    for lesson in lessons:
        prog = session.exec(
            select(LessonProgress).where(
                LessonProgress.user_id == user_id,
                LessonProgress.lesson_id == lesson.id,
            )
        ).first()
        if prog is None or prog.status != ProgressStatus.completed:
            return False
    return True
