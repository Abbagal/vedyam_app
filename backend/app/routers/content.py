from fastapi import APIRouter, Depends, HTTPException
from sqlmodel import Session, select

from app.core.db import get_session
from app.core.deps import get_current_user
from app.models import (
    Course,
    Lesson,
    LessonBlock,
    LessonProgress,
    ProgressStatus,
    Stream,
    User,
)
from app.schemas import (
    BlockOut,
    CourseOut,
    LessonOut,
    StreamOut,
)
from app.services import ensure_course_progress_seeded

router = APIRouter(prefix="/content", tags=["content"])


@router.get("/streams", response_model=list[StreamOut])
def list_streams(session: Session = Depends(get_session)):
    return session.exec(select(Stream).order_by(Stream.order)).all()


@router.get("/streams/{stream_id}/courses", response_model=list[CourseOut])
def list_courses(
    stream_id: int,
    session: Session = Depends(get_session),
    user: User = Depends(get_current_user),
):
    courses = session.exec(
        select(Course).where(Course.stream_id == stream_id).order_by(Course.order)
    ).all()
    out: list[CourseOut] = []
    for c in courses:
        lessons = session.exec(
            select(Lesson).where(Lesson.course_id == c.id)
        ).all()
        lesson_ids = [l.id for l in lessons]
        completed = 0
        if lesson_ids:
            completed = len(
                session.exec(
                    select(LessonProgress).where(
                        LessonProgress.user_id == user.id,
                        LessonProgress.lesson_id.in_(lesson_ids),
                        LessonProgress.status == ProgressStatus.completed,
                    )
                ).all()
            )
        out.append(
            CourseOut(
                id=c.id,
                stream_id=c.stream_id,
                slug=c.slug,
                title=c.title,
                theme=c.theme,
                description=c.description,
                order=c.order,
                lesson_count=len(lessons),
                completed_count=completed,
            )
        )
    return out


@router.get("/courses/{course_id}/lessons", response_model=list[LessonOut])
def list_lessons(
    course_id: int,
    session: Session = Depends(get_session),
    user: User = Depends(get_current_user),
):
    course = session.get(Course, course_id)
    if not course:
        raise HTTPException(status_code=404, detail="Course not found")

    # Seed progress rows (block 0 available, rest locked) on first visit.
    ensure_course_progress_seeded(session, user.id, course_id)
    session.commit()

    lessons = session.exec(
        select(Lesson).where(Lesson.course_id == course_id).order_by(Lesson.order)
    ).all()

    out: list[LessonOut] = []
    for lesson in lessons:
        prog = session.exec(
            select(LessonProgress).where(
                LessonProgress.user_id == user.id,
                LessonProgress.lesson_id == lesson.id,
            )
        ).first()
        out.append(
            LessonOut(
                id=lesson.id,
                course_id=lesson.course_id,
                title=lesson.title,
                order=lesson.order,
                block_index=lesson.block_index,
                xp_reward=lesson.xp_reward,
                status=prog.status.value if prog else ProgressStatus.locked.value,
                blocks=[],
            )
        )
    return out


@router.get("/lessons/{lesson_id}", response_model=LessonOut)
def get_lesson(
    lesson_id: int,
    session: Session = Depends(get_session),
    user: User = Depends(get_current_user),
):
    lesson = session.get(Lesson, lesson_id)
    if not lesson:
        raise HTTPException(status_code=404, detail="Lesson not found")

    prog = session.exec(
        select(LessonProgress).where(
            LessonProgress.user_id == user.id,
            LessonProgress.lesson_id == lesson_id,
        )
    ).first()
    if prog and prog.status == ProgressStatus.locked:
        raise HTTPException(status_code=403, detail="Lesson is locked")

    blocks = session.exec(
        select(LessonBlock)
        .where(LessonBlock.lesson_id == lesson_id)
        .order_by(LessonBlock.order)
    ).all()

    return LessonOut(
        id=lesson.id,
        course_id=lesson.course_id,
        title=lesson.title,
        order=lesson.order,
        block_index=lesson.block_index,
        xp_reward=lesson.xp_reward,
        status=prog.status.value if prog else ProgressStatus.available.value,
        blocks=[
            BlockOut(
                id=b.id,
                order=b.order,
                type=b.type.value,
                title=b.title,
                body=b.body,
                media_url=b.media_url,
                data=b.data,
            )
            for b in blocks
        ],
    )
