from datetime import date

from fastapi import APIRouter, Depends, HTTPException
from sqlmodel import Session, select

from app.core.db import get_session
from app.core.deps import get_current_user
from app.models import SadhanaActivity, SadhanaLog, User
from app.schemas import (
    LeaderboardEntry,
    SadhanaActivityOut,
    SadhanaCompleteIn,
)
from app.services import award_xp, touch_streak

router = APIRouter(prefix="/sadhana", tags=["sadhana"])


@router.get("/activities", response_model=list[SadhanaActivityOut])
def list_activities(
    session: Session = Depends(get_session),
    user: User = Depends(get_current_user),
):
    activities = session.exec(select(SadhanaActivity)).all()
    today = date.today()
    done_ids = {
        log.activity_id
        for log in session.exec(
            select(SadhanaLog).where(
                SadhanaLog.user_id == user.id,
                SadhanaLog.done_on == today,
            )
        ).all()
    }
    return [
        SadhanaActivityOut(
            id=a.id,
            slug=a.slug,
            type=a.type.value,
            title=a.title,
            description=a.description,
            duration_minutes=a.duration_minutes,
            audio_url=a.audio_url,
            points=a.points,
            done_today=a.id in done_ids,
        )
        for a in activities
    ]


@router.post("/complete", response_model=SadhanaActivityOut)
def complete_activity(
    data: SadhanaCompleteIn,
    session: Session = Depends(get_session),
    user: User = Depends(get_current_user),
):
    activity = session.get(SadhanaActivity, data.activity_id)
    if not activity:
        raise HTTPException(status_code=404, detail="Activity not found")

    today = date.today()
    already = session.exec(
        select(SadhanaLog).where(
            SadhanaLog.user_id == user.id,
            SadhanaLog.activity_id == activity.id,
            SadhanaLog.done_on == today,
        )
    ).first()

    if not already:
        session.add(
            SadhanaLog(
                user_id=user.id,
                activity_id=activity.id,
                done_on=today,
                points=activity.points,
            )
        )
        award_xp(user, activity.points)
        touch_streak(user)
        session.add(user)
        session.commit()

    return SadhanaActivityOut(
        id=activity.id,
        slug=activity.slug,
        type=activity.type.value,
        title=activity.title,
        description=activity.description,
        duration_minutes=activity.duration_minutes,
        audio_url=activity.audio_url,
        points=activity.points,
        done_today=True,
    )


@router.get("/leaderboard", response_model=list[LeaderboardEntry])
def leaderboard(
    session: Session = Depends(get_session),
    user: User = Depends(get_current_user),
):
    users = session.exec(
        select(User).order_by(User.streak_count.desc(), User.xp.desc()).limit(20)
    ).all()
    return [
        LeaderboardEntry(
            user_id=u.id, name=u.name, streak_count=u.streak_count, xp=u.xp
        )
        for u in users
    ]
