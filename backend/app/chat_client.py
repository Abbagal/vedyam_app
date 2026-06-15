"""Pluggable chat client.

The conversational AI ("Sastra LLM" chatbot) is built by a teammate as a
separate service. We integrate it here through a single seam so the rest of the
app never changes when the real endpoint is wired in.

- If CHAT_SERVICE_URL is set, we POST to it and pass the response through.
- Otherwise we fall back to a child-safe canned responder so the Explore and
  Revise features are fully demoable end-to-end today.
"""
import httpx

from app.core.config import settings
from app.schemas import ChatIn, ChatOut


async def _call_external(payload: ChatIn) -> ChatOut:
    headers = {}
    if settings.chat_service_api_key:
        headers["Authorization"] = f"Bearer {settings.chat_service_api_key}"
    async with httpx.AsyncClient(timeout=30) as client:
        resp = await client.post(
            settings.chat_service_url,
            json=payload.model_dump(),
            headers=headers,
        )
        resp.raise_for_status()
        data = resp.json()
    # Be liberal in what we accept from the teammate's service.
    return ChatOut(
        reply=data.get("reply") or data.get("message") or data.get("content", ""),
        suggestions=data.get("suggestions", []),
    )


def _stub(payload: ChatIn) -> ChatOut:
    msg = payload.message.lower().strip()
    ctx = payload.context or {}
    topic = ctx.get("topic") or ctx.get("lesson_title")

    if any(w in msg for w in ("hanuman", "bajrang")):
        reply = (
            "Hanuman is the great devotee of Lord Rama! He is famous for his "
            "courage, strength, and selfless service. He leapt across the ocean "
            "to find Mata Sita. 🐒💪"
        )
        sugg = ["How strong was Hanuman?", "Tell me a Hanuman story", "What is bhakti?"]
    elif any(w in msg for w in ("krishna", "gita", "arjuna")):
        reply = (
            "In the Bhagavad Gita, Lord Krishna guides Arjuna to do his duty "
            "(dharma) with a calm mind, without worrying only about results. 🪈"
        )
        sugg = ["What is dharma?", "Who was Arjuna?", "Why a war happened?"]
    elif "why" in msg:
        reply = (
            f"Great 'why' question! {topic or 'This idea'} teaches us to think "
            "about our choices. Doing the right thing, even when it's hard, is "
            "what dharma means. What part should we explore next?"
        )
        sugg = ["Give an example", "Tell me a story", "How can I practise this?"]
    else:
        base = f"about {topic}" if topic else "about the Shastras"
        reply = (
            f"That's a wonderful question! Let's explore {base} together. "
            "Ask me 'why', 'how', or 'what' and I'll explain it simply. 🙏"
        )
        sugg = ["Tell me a story", "Who are the main characters?", "What is the lesson?"]
    return ChatOut(reply=reply, suggestions=sugg)


async def get_reply(payload: ChatIn) -> ChatOut:
    if settings.chat_service_url:
        try:
            return await _call_external(payload)
        except Exception:
            # Never break the app if the teammate's service is down.
            return _stub(payload)
    return _stub(payload)
