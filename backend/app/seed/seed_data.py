"""Idempotent seed of streams, courses, lessons, quizzes, and sadhana.

Run:  python -m app.seed.seed_data
Safe to run repeatedly (skips if streams already exist).
"""
from sqlmodel import Session, select

from app.core.db import engine, init_db
from app.models import (
    BlockType,
    Course,
    Lesson,
    LessonBlock,
    QuestionType,
    QuizQuestion,
    SadhanaActivity,
    SadhanaType,
    Stream,
)

STREAMS = [
    {
        "slug": "mahabharata",
        "title": "Mahabharata",
        "description": "Dharma, choices, characters, war & ethics",
        "icon": "🏹",
        "color": "#FF6B35",
        "order": 0,
    },
    {
        "slug": "ramayana",
        "title": "Ramayana",
        "description": "Values, devotion, leadership, ideal conduct",
        "icon": "🏵️",
        "color": "#4CAF50",
        "order": 1,
    },
    {
        "slug": "bhagavad-gita",
        "title": "Bhagavad Gita",
        "description": "Philosophy, action, devotion, self-mastery",
        "icon": "🪈",
        "color": "#3F51B5",
        "order": 2,
    },
    {
        "slug": "upanishads",
        "title": "Upanishads",
        "description": "Foundational wisdom through stories & analogies",
        "icon": "🕉️",
        "color": "#9C27B0",
        "order": 3,
    },
]


def _lesson(title, order, block_index, blocks):
    return {
        "title": title,
        "order": order,
        "block_index": block_index,
        "blocks": blocks,
    }


# A fully fleshed-out course for Mahabharata > Dharma & Duty.
DHARMA_LESSONS = [
    _lesson(
        "What is Dharma?",
        0,
        0,
        [
            {
                "type": BlockType.story,
                "title": "A question for the prince",
                "body": (
                    "Young Yudhishthira was asked: 'What is the most important "
                    "thing in life?' He smiled and said, 'To always do what is "
                    "right — that is dharma.'"
                ),
                "media_url": "",
            },
            {
                "type": BlockType.explanation,
                "title": "Dharma = doing what is right",
                "body": (
                    "Dharma means our duty — the right way to act. It is being "
                    "honest, kind, and brave even when it is difficult."
                ),
                "media_url": "",
            },
            {
                "type": BlockType.interaction,
                "title": "Your turn",
                "body": "Pick the action that follows dharma.",
                "data": {
                    "choices": [
                        "Help a friend who fell down",
                        "Laugh at someone's mistake",
                    ],
                    "correct": 0,
                },
            },
        ],
    ),
    _lesson(
        "The Five Pandavas",
        1,
        0,
        [
            {
                "type": BlockType.story,
                "title": "Five brave brothers",
                "body": (
                    "Yudhishthira, Bhima, Arjuna, Nakula and Sahadeva were the "
                    "five Pandava brothers. Each had a special gift."
                ),
                "media_url": "",
            },
            {
                "type": BlockType.explanation,
                "title": "Strength in togetherness",
                "body": (
                    "The Pandavas stayed united and supported one another. "
                    "Together they were far stronger than alone."
                ),
                "media_url": "",
            },
        ],
    ),
    _lesson(
        "Choosing the Right Path",
        2,
        0,
        [
            {
                "type": BlockType.story,
                "title": "A hard choice",
                "body": (
                    "When the Pandavas were tricked into losing their kingdom, "
                    "they chose patience and truth over anger and revenge."
                ),
                "media_url": "",
            },
            {
                "type": BlockType.explanation,
                "title": "Patience is strength",
                "body": (
                    "Doing the right thing sometimes means waiting calmly "
                    "instead of reacting in anger."
                ),
                "media_url": "",
            },
        ],
    ),
    # Block 1 (locked until block 0 + quiz done)
    _lesson(
        "Krishna's Wisdom",
        3,
        1,
        [
            {
                "type": BlockType.story,
                "title": "The wise friend",
                "body": (
                    "Lord Krishna was a guide and friend to the Pandavas. He "
                    "always reminded them to follow dharma."
                ),
                "media_url": "",
            },
            {
                "type": BlockType.explanation,
                "title": "Good guidance matters",
                "body": "A wise friend helps us choose the right path.",
                "media_url": "",
            },
        ],
    ),
    _lesson(
        "Duty Before Reward",
        4,
        1,
        [
            {
                "type": BlockType.explanation,
                "title": "Do your best, leave the rest",
                "body": (
                    "Krishna taught Arjuna to focus on doing his duty well, "
                    "and not to worry only about winning or losing."
                ),
                "media_url": "",
            },
        ],
    ),
]

DHARMA_QUIZZES = {
    0: [
        {
            "type": QuestionType.mcq,
            "prompt": "What does 'dharma' mean?",
            "options": ["Doing what is right", "Winning a game", "Being rich"],
            "correct_index": 0,
            "explanation": "Dharma means our duty — doing what is right.",
        },
        {
            "type": QuestionType.mcq,
            "prompt": "How many Pandava brothers were there?",
            "options": ["Three", "Five", "Seven"],
            "correct_index": 1,
            "explanation": "There were five Pandava brothers.",
        },
        {
            "type": QuestionType.scenario,
            "prompt": (
                "Your friend dropped their books. Following dharma, you should:"
            ),
            "options": ["Walk away", "Help pick them up", "Laugh"],
            "correct_index": 1,
            "explanation": "Helping others is following dharma.",
        },
        {
            "type": QuestionType.mcq,
            "prompt": "What gave the Pandavas their strength?",
            "options": ["Staying united", "Being angry", "Being alone"],
            "correct_index": 0,
            "explanation": "Togetherness made them strong.",
        },
        {
            "type": QuestionType.mcq,
            "prompt": "When tricked, the Pandavas chose:",
            "options": ["Revenge", "Patience and truth", "To give up forever"],
            "correct_index": 1,
            "explanation": "They chose patience and truth.",
        },
    ],
    1: [
        {
            "type": QuestionType.mcq,
            "prompt": "Who guided the Pandavas with wisdom?",
            "options": ["Lord Krishna", "Ravana", "Nobody"],
            "correct_index": 0,
            "explanation": "Lord Krishna was their wise guide.",
        },
        {
            "type": QuestionType.mcq,
            "prompt": "Krishna taught Arjuna to focus on:",
            "options": ["Only winning", "Doing his duty well", "Becoming famous"],
            "correct_index": 1,
            "explanation": "Do your duty well; don't worry only about results.",
        },
        {
            "type": QuestionType.scenario,
            "prompt": "Before a test, the best attitude is to:",
            "options": [
                "Study well and stay calm",
                "Only think about the marks",
                "Give up",
            ],
            "correct_index": 0,
            "explanation": "Do your best and stay calm — that is the lesson.",
        },
    ],
}

# Lighter courses to show the map UI; lessons can be expanded later.
MAHABHARATA_COURSES = [
    {
        "slug": "dharma-and-duty",
        "title": "Dharma & Duty",
        "theme": "Doing what is right",
        "description": "Learn what dharma means through the Pandavas.",
        "order": 0,
        "lessons": DHARMA_LESSONS,
        "quizzes": DHARMA_QUIZZES,
    },
    {
        "slug": "friendship-and-loyalty",
        "title": "Friendship & Loyalty",
        "theme": "True friends",
        "description": "Krishna and Arjuna's timeless friendship.",
        "order": 1,
        "lessons": [
            _lesson(
                "A True Friend",
                0,
                0,
                [
                    {
                        "type": BlockType.story,
                        "title": "Always there",
                        "body": (
                            "Krishna stood by Arjuna in every difficulty, "
                            "showing what loyalty truly means."
                        ),
                        "media_url": "",
                    }
                ],
            ),
        ],
        "quizzes": {
            0: [
                {
                    "type": QuestionType.mcq,
                    "prompt": "A true friend is someone who:",
                    "options": [
                        "Stands by you in difficulty",
                        "Leaves when it's hard",
                        "Only plays with you",
                    ],
                    "correct_index": 0,
                    "explanation": "True friends stay with us in hard times.",
                },
            ]
        },
    },
]

SADHANA_ACTIVITIES = [
    {
        "slug": "morning-om",
        "type": SadhanaType.chanting,
        "title": "Morning Om Chant",
        "description": "Chant Om three times to start the day calmly.",
        "duration_minutes": 2,
        "points": 5,
    },
    {
        "slug": "breathe-calm",
        "type": SadhanaType.meditation,
        "title": "Calm Breathing",
        "description": "A 3-minute guided breathing meditation.",
        "duration_minutes": 3,
        "points": 5,
    },
    {
        "slug": "gratitude",
        "type": SadhanaType.reflection,
        "title": "Gratitude Moment",
        "description": "Think of one thing you are thankful for today.",
        "duration_minutes": 1,
        "points": 5,
    },
]


def seed() -> None:
    init_db()
    with Session(engine) as s:
        if s.exec(select(Stream)).first():
            print("Already seeded - skipping.")
            return

        stream_by_slug = {}
        for sd in STREAMS:
            stream = Stream(**sd)
            s.add(stream)
            s.commit()
            s.refresh(stream)
            stream_by_slug[sd["slug"]] = stream

        maha = stream_by_slug["mahabharata"]
        for cd in MAHABHARATA_COURSES:
            course = Course(
                stream_id=maha.id,
                slug=cd["slug"],
                title=cd["title"],
                theme=cd["theme"],
                description=cd["description"],
                order=cd["order"],
            )
            s.add(course)
            s.commit()
            s.refresh(course)

            for ld in cd["lessons"]:
                lesson = Lesson(
                    course_id=course.id,
                    title=ld["title"],
                    order=ld["order"],
                    block_index=ld["block_index"],
                )
                s.add(lesson)
                s.commit()
                s.refresh(lesson)
                for i, bd in enumerate(ld["blocks"]):
                    s.add(
                        LessonBlock(
                            lesson_id=lesson.id,
                            order=i,
                            type=bd["type"],
                            title=bd.get("title", ""),
                            body=bd.get("body", ""),
                            media_url=bd.get("media_url", ""),
                            data=bd.get("data"),
                        )
                    )
                s.commit()

            for block_index, questions in cd["quizzes"].items():
                for i, qd in enumerate(questions):
                    s.add(
                        QuizQuestion(
                            course_id=course.id,
                            block_index=block_index,
                            order=i,
                            type=qd["type"],
                            prompt=qd["prompt"],
                            options=qd["options"],
                            correct_index=qd["correct_index"],
                            explanation=qd["explanation"],
                        )
                    )
                s.commit()

        for ad in SADHANA_ACTIVITIES:
            s.add(SadhanaActivity(**ad))
        s.commit()

        print("Seed complete OK")


if __name__ == "__main__":
    seed()
