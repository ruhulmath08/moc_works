from datetime import datetime, timedelta, timezone

from sqlalchemy import inspect, text

from app.database import SessionLocal, engine
from app.models import Video

_START = datetime(2026, 12, 1, tzinfo=timezone.utc)

CATALOG = [
    {
        "id": "pregnancy-minor-troubles",
        "title": "Minor troubles during pregnancy",
        "caption": "Rest, warning signs, and when to call your clinic",
        "description": "A short briefing on common discomforts in pregnancy and which changes should be checked at a prenatal visit.",
        "category": "Women's health",
        "duration_seconds": 635,
        "video_url": "https://upload.wikimedia.org/wikipedia/commons/transcoded/c/c0/Big_Buck_Bunny_4K.webm/Big_Buck_Bunny_4K.webm.240p.vp9.webm",
        "is_new": True,
        "created_at": _START + timedelta(days=8),
    },
    {
        "id": "skin-and-hormones",
        "title": "Skin, hormones, and daily care",
        "caption": "Simple care when hormones change your skin",
        "description": "How hormone shifts show up on skin, and a plain daily routine that does not depend on a long product list.",
        "category": "Women's health",
        "duration_seconds": 888,
        "video_url": "https://upload.wikimedia.org/wikipedia/commons/transcoded/f/f1/Sintel_movie_4K.webm/Sintel_movie_4K.webm.240p.vp9.webm",
        "is_new": True,
        "created_at": _START + timedelta(days=7),
    },
    {
        "id": "settle-your-nerves",
        "title": "A short routine to settle your nerves",
        "caption": "A calm routine you can do at a desk",
        "description": "A brief breathing and posture routine for the middle of a busy day.",
        "category": "Movement",
        "duration_seconds": 464,
        "video_url": "https://upload.wikimedia.org/wikipedia/commons/transcoded/a/a5/Spring_-_Blender_Open_Movie.webm/Spring_-_Blender_Open_Movie.webm.240p.vp9.webm",
        "is_new": False,
        "created_at": _START + timedelta(days=6),
    },
    {
        "id": "lighter-back",
        "title": "Pilates for a lighter back",
        "caption": "Small movements that unload the lower back",
        "description": "Gentle floor work aimed at people who sit most of the day and want a lighter lower back.",
        "category": "Movement",
        "duration_seconds": 185,
        "video_url": "https://upload.wikimedia.org/wikipedia/commons/transcoded/3/3f/Coffee_Run_-_Blender_Open_Movie-full_movie.webm/Coffee_Run_-_Blender_Open_Movie-full_movie.webm.240p.vp9.webm",
        "is_new": False,
        "created_at": _START + timedelta(days=5),
    },
    {
        "id": "everyday-cancer-risk",
        "title": "Habits that lower everyday cancer risk",
        "caption": "Sleep, movement, food, and screening",
        "description": "The everyday habits clinicians mention most often, and why none of them replaces a screening visit.",
        "category": "Prevention",
        "duration_seconds": 731,
        "video_url": "https://upload.wikimedia.org/wikipedia/commons/transcoded/3/36/Cosmos_Laundromat_-_First_Cycle_-_Official_Blender_Foundation_release.webm/Cosmos_Laundromat_-_First_Cycle_-_Official_Blender_Foundation_release.webm.240p.vp9.webm",
        "is_new": False,
        "created_at": _START + timedelta(days=4),
    },
    {
        "id": "screening-visit",
        "title": "What a screening visit is for",
        "caption": "What happens in the room, and what the results mean",
        "description": "A walkthrough of a routine screening visit so the appointment feels familiar before you go.",
        "category": "Prevention",
        "duration_seconds": 658,
        "video_url": "https://upload.wikimedia.org/wikipedia/commons/transcoded/a/a2/Elephants_Dream_%282006%29.webm/Elephants_Dream_%282006%29.webm.240p.vp9.webm",
        "is_new": False,
        "created_at": _START + timedelta(days=3),
    },
    {
        "id": "walk-for-circulation",
        "title": "A walk that gets blood moving",
        "caption": "An easy pace you can repeat after meals",
        "description": "How a short walk after meals supports circulation, and how to keep the pace easy enough to continue.",
        "category": "Movement",
        "duration_seconds": 630,
        "video_url": "https://upload.wikimedia.org/wikipedia/commons/transcoded/7/76/Sprite_Fright_-_Blender_Open_Movie-full_movie.webm/Sprite_Fright_-_Blender_Open_Movie-full_movie.webm.240p.vp9.webm",
        "is_new": False,
        "created_at": _START + timedelta(days=2),
    },
    {
        "id": "drink-for-hot-days",
        "title": "A cool drink for hot days",
        "caption": "Fluid, salt, and what to skip in the heat",
        "description": "A practical look at staying hydrated in hot weather without overdoing sweet drinks.",
        "category": "Daily habits",
        "duration_seconds": 734,
        "video_url": "https://upload.wikimedia.org/wikipedia/commons/transcoded/c/cb/Tears_of_Steel_1080p.webm/Tears_of_Steel_1080p.webm.240p.vp9.webm",
        "is_new": True,
        "created_at": _START + timedelta(days=1),
    },
]

# Longer open movies, reused so every added video still runs for more than two minutes.
_SOURCES = [(item["duration_seconds"], item["video_url"]) for item in CATALOG]

_MORE = [
    ("sleep-after-a-late-shift", "Sleep after a late shift", "How to wind down when the day ran long", "Sleep"),
    ("morning-light", "Morning light and an earlier bedtime", "Use daylight to make sleep come easier", "Sleep"),
    ("naps-that-leave-the-night", "Naps that still leave the night", "How long to rest without losing bedtime", "Sleep"),
    ("screens-and-sleep", "Screens off before bed", "A simple cutoff that makes it easier to fall asleep", "Sleep"),
    ("waking-at-night", "Waking at night and getting back", "What to do in the first minutes after you wake", "Sleep"),
    ("shift-work-sleep", "Sleep when your shift changes", "Protecting rest on a rotating schedule", "Sleep"),
    ("bedroom-that-stays-cool", "A bedroom that stays cool", "Temperature, dark, and noise that help sleep", "Sleep"),
    ("caffeine-cutoff", "A caffeine cutoff that works", "When the last cup still affects bedtime", "Sleep"),
    ("breakfast-you-can-repeat", "Breakfast you can repeat", "A morning plate that does not take planning", "Food"),
    ("lunch-away-from-the-desk", "Lunch away from the desk", "A short break that makes the afternoon easier", "Food"),
    ("salt-and-home-cooking", "Salt and home cooking", "How much salt is already in everyday food", "Food"),
    ("snacks-between-meetings", "Snacks between meetings", "Food that holds you until the next meal", "Food"),
    ("eating-when-appetite-drops", "Eating when appetite drops", "Small meals for days when nothing sounds good", "Food"),
    ("water-with-meals", "Water with meals", "Drinking enough without forcing a huge bottle", "Food"),
    ("cooking-for-one", "Cooking for one", "Meals that do not leave three days of leftovers", "Food"),
    ("reading-a-label", "Reading a food label", "The three lines worth checking first", "Food"),
    ("pelvic-floor-basics", "Pelvic floor basics", "Everyday strength without a long routine", "Women's health"),
    ("periods-and-energy", "Periods and energy", "What changes through the month, and what helps", "Women's health"),
    ("after-a-birth", "Moving after a birth", "When to start, and what to leave for later", "Women's health"),
    ("breast-changes-to-mention", "Breast changes to mention", "What is common, and what to show a clinician", "Women's health"),
    ("menopause-and-sleep", "Menopause and sleep", "Night sweats, waking, and a cooler room", "Women's health"),
    ("iron-and-heavy-days", "Iron and heavy days", "Food and follow-up when periods leave you tired", "Women's health"),
    ("prenatal-visits", "What prenatal visits cover", "The checks that happen, visit by visit", "Women's health"),
    ("bladder-leaks", "Bladder leaks during the day", "Small habits that reduce leaks", "Women's health"),
    ("stairs-instead-of-the-lift", "Stairs instead of the lift", "How to add climbing without a workout block", "Movement"),
    ("desk-shoulders", "Shoulders after a desk day", "A few minutes for a neck that has been still", "Movement"),
    ("hips-after-sitting", "Hips after sitting", "Standing breaks that undo a long chair", "Movement"),
    ("balance-near-the-sink", "Balance near the sink", "A safe place to practice staying steady", "Movement"),
    ("walking-meetings", "Walking meetings", "How to take a call on your feet", "Movement"),
    ("strength-with-a-backpack", "Strength with a backpack", "Using a bag you already carry", "Movement"),
    ("easy-pace-intervals", "Easy pace, then a little faster", "Intervals that stay conversational", "Movement"),
    ("stretch-before-bed", "A stretch before bed", "Movements that do not wake you up", "Movement"),
    ("blood-pressure-at-home", "Blood pressure at home", "How to measure, and when to write it down", "Prevention"),
    ("vaccines-for-adults", "Vaccines for adults", "The ones clinicians still ask about", "Prevention"),
    ("skin-checks", "A skin check you can do", "What to photograph and what to book", "Prevention"),
    ("family-history", "Family history at a visit", "What to tell the clinician in a few minutes", "Prevention"),
    ("dental-and-the-rest", "Dental care and the rest of you", "Why gum care shows up in other visits", "Prevention"),
    ("hearing-in-noisy-rooms", "Hearing in noisy rooms", "When to get a check instead of guessing", "Prevention"),
    ("falls-at-home", "Falls at home", "The corners and cords worth fixing first", "Prevention"),
    ("cholesterol-without-fear", "Cholesterol without the scare", "What the numbers are for, in plain words", "Prevention"),
    ("hands-and-winter-air", "Hands and winter air", "A small routine when skin cracks", "Daily habits"),
    ("standing-while-you-wait", "Standing while you wait", "Using queues and kettles as movement", "Daily habits"),
    ("glass-before-coffee", "A glass before coffee", "One drink that is easy to keep", "Daily habits"),
    ("shoes-that-let-you-walk", "Shoes that let you walk", "What to look for when your feet ache", "Daily habits"),
    ("breathing-in-a-meeting", "Breathing in a meeting", "A quiet reset no one else notices", "Daily habits"),
    ("sunlight-on-a-workday", "Sunlight on a workday", "A short step outside between tasks", "Daily habits"),
    ("evening-reset", "An evening reset", "Closing the day so tomorrow starts cleaner", "Daily habits"),
    ("phone-out-of-reach", "The phone out of reach", "A place to put it during meals", "Daily habits"),
]

for index, (slug, title, caption, category) in enumerate(_MORE):
    duration_seconds, video_url = _SOURCES[index % len(_SOURCES)]
    CATALOG.append(
        {
            "id": slug,
            "title": title,
            "caption": caption,
            "description": f"{caption}.",
            "category": category,
            "duration_seconds": duration_seconds,
            "video_url": video_url,
            "is_new": index < 4,
            "created_at": _START + timedelta(days=9 + index),
        }
    )


def _thumbnail_url(video_url: str, seek: int) -> str:
    rest = video_url.split("/transcoded/", 1)[1]
    first, second, filename, _transcode = rest.split("/", 3)
    return (
        "https://thumb.wikimedia.org/wikipedia/commons/thumb/"
        f"{first}/{second}/{filename}/960px-seek%3D{seek}-{filename}.jpg"
    )


for index, item in enumerate(CATALOG):
    span = max(item["duration_seconds"] - 40, 1)
    item["thumbnail_url"] = _thumbnail_url(item["video_url"], 20 + (index * 47) % span)

_EDITABLE = (
    "title",
    "caption",
    "description",
    "category",
    "duration_seconds",
    "video_url",
    "thumbnail_url",
    "is_new",
)


def _ensure_thumbnail_column() -> None:
    columns = {column["name"] for column in inspect(engine).get_columns("videos")}
    if "thumbnail_url" not in columns:
        with engine.begin() as connection:
            connection.execute(text("ALTER TABLE videos ADD COLUMN thumbnail_url VARCHAR(1000)"))


def seed_videos() -> None:
    _ensure_thumbnail_column()
    db = SessionLocal()
    try:
        for item in CATALOG:
            row = db.get(Video, item["id"])
            if row is None:
                db.add(Video(**item, view_count=0))
                continue
            for key in _EDITABLE:
                setattr(row, key, item[key])
        db.commit()
    finally:
        db.close()
