from fastapi import APIRouter, Depends

from app.chat_client import get_reply
from app.core.deps import get_current_user
from app.models import User
from app.schemas import ChatIn, ChatOut

router = APIRouter(prefix="/chat", tags=["chat"])


@router.post("", response_model=ChatOut)
async def chat(data: ChatIn, user: User = Depends(get_current_user)):
    """Explore / Revise conversational endpoint.

    Proxies to the teammate's chatbot service when configured, otherwise uses
    a built-in child-safe stub responder.
    """
    return await get_reply(data)
