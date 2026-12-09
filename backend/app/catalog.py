"""Illustrative content ONLY; must be reviewed before being prescribed as training advice."""
from .models import Exercise

EXERCISES = [
    ("wall_pushup", "Wall push-ups", "Upper body", "Chest · Arms", "None", "Beginner", 10, "A supported pushing movement with an upright body position.", "↗"),
    ("squat", "Bodyweight squat", "Lower body", "Quads · Glutes", "None", "Beginner", 15, "A bodyweight squat pattern. Focus on comfortable, controlled motion.", "◉"),
    ("plank", "Forearm plank", "Core", "Core", "None", "Beginner", 10, "A stationary core exercise. Avoid forcing a painful position.", "▰"),
    ("pushup", "Push-up", "Upper body", "Chest · Arms", "None", "Intermediate", 15, "A floor-based pushing movement.", "↗"),
    ("lunge", "Reverse lunge", "Lower body", "Quads · Glutes", "None", "Intermediate", 15, "A stepping exercise requiring balance and control.", "↘"),
    ("mountain", "Mountain climber", "Conditioning", "Core · Legs", "None", "Intermediate", 12, "An alternating leg movement from a plank position.", "⚡"),
]

TEMPLATES = [
    {"id": "foundation", "name": "Foundations", "tagline": "Start with the basics", "level": "Beginner", "duration_minutes": 20, "sessions_per_week": 3, "glyph": "◎", "days": ["Mobility & basics", "Bodyweight fundamentals", "Recovery & consistency"]},
    {"id": "strength", "name": "Strength Builder", "tagline": "Own each repetition", "level": "Intermediate", "duration_minutes": 30, "sessions_per_week": 3, "glyph": "✦", "days": ["Upper body", "Lower body", "Full-body"]},
    {"id": "momentum", "name": "Momentum", "tagline": "Find a sustainable rhythm", "level": "Beginner", "duration_minutes": 15, "sessions_per_week": 4, "glyph": "↗", "days": ["Light movement", "Bodyweight basics", "Rest / mobility", "Mix & repeat"]},
]


def seed_exercises(db):
    """Insert only missing exercise records, never overwrite edited user data."""
    for values in EXERCISES:
        if db.get(Exercise, values[0]) is None:
            db.add(Exercise(id=values[0], name=values[1], category=values[2], muscle_group=values[3], equipment=values[4], level=values[5], duration_minutes=values[6], description=values[7], glyph=values[8]))
    db.commit()


def exercise_dict(exercise):
    return {key: getattr(exercise, key) for key in ("id", "name", "category", "muscle_group", "equipment", "level", "duration_minutes", "description", "glyph")}
