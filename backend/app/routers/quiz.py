from fastapi import APIRouter, Depends, HTTPException
from sqlmodel import Session, select

from app.core.db import get_session
from app.core.deps import get_current_user
from app.models import QuizQuestion, User
from app.schemas import (
    QuestionOut,
    QuestionResult,
    QuizOut,
    QuizResultOut,
    QuizSubmitIn,
)
from app.services import (
    PASS_RATIO,
    award_xp,
    block_lessons_completed,
    touch_streak,
    unlock_next_block,
)

router = APIRouter(prefix="/quiz", tags=["quiz"])

QUIZ_XP = 20


@router.get("/courses/{course_id}/blocks/{block_index}", response_model=QuizOut)
def get_quiz(
    course_id: int,
    block_index: int,
    session: Session = Depends(get_session),
    user: User = Depends(get_current_user),
):
    questions = session.exec(
        select(QuizQuestion)
        .where(
            QuizQuestion.course_id == course_id,
            QuizQuestion.block_index == block_index,
        )
        .order_by(QuizQuestion.order)
    ).all()
    if not questions:
        raise HTTPException(status_code=404, detail="No quiz for this block")
    return QuizOut(
        course_id=course_id,
        block_index=block_index,
        questions=[
            QuestionOut(
                id=q.id,
                type=q.type.value,
                prompt=q.prompt,
                image_url=q.image_url,
                options=q.options,
            )
            for q in questions
        ],
    )


@router.post("/submit", response_model=QuizResultOut)
def submit_quiz(
    data: QuizSubmitIn,
    session: Session = Depends(get_session),
    user: User = Depends(get_current_user),
):
    questions = session.exec(
        select(QuizQuestion).where(
            QuizQuestion.course_id == data.course_id,
            QuizQuestion.block_index == data.block_index,
        )
    ).all()
    if not questions:
        raise HTTPException(status_code=404, detail="No quiz for this block")

    by_id = {q.id: q for q in questions}
    answer_map = {a.question_id: a.selected_index for a in data.answers}

    results: list[QuestionResult] = []
    score = 0
    for q in questions:
        selected = answer_map.get(q.id, -1)
        correct = selected == q.correct_index
        if correct:
            score += 1
        results.append(
            QuestionResult(
                question_id=q.id,
                correct=correct,
                correct_index=q.correct_index,
                explanation=q.explanation,
            )
        )

    total = len(questions)
    passed = total > 0 and (score / total) >= PASS_RATIO

    xp_earned = 0
    unlocked = None
    if passed:
        # Only unlock if the block's lessons are actually done.
        if block_lessons_completed(
            session, user.id, data.course_id, data.block_index
        ):
            unlocked = unlock_next_block(
                session, user.id, data.course_id, data.block_index
            )
        xp_earned = QUIZ_XP
        award_xp(user, xp_earned)
        touch_streak(user)
        session.add(user)
        session.commit()
        session.refresh(user)

    return QuizResultOut(
        score=score,
        total=total,
        passed=passed,
        xp_earned=xp_earned,
        results=results,
        unlocked_block_index=unlocked,
    )
