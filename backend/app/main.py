"""ThenicsAI API: profiles, catalog, plans, manual activity, secure billing."""
import hmac
import os
from contextlib import asynccontextmanager
from datetime import datetime
from typing import Annotated
from uuid import UUID
import httpx
from fastapi import FastAPI, Depends, HTTPException, Header, Request
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from sqlalchemy import select, func
from sqlalchemy.orm import Session
from .auth import current_user_id
from .billing import billing_status, sync_billing
from .catalog import TEMPLATES, exercise_dict, seed_exercises
from .db import Base, SessionLocal, engine, get_db
from .models import Profile, Exercise, Plan, WorkoutSession, BillingEvent


@asynccontextmanager
async def lifespan(app: FastAPI):
    # MVP bootstrap only: use Alembic migrations for production schema upgrades.
    Base.metadata.create_all(engine)
    with SessionLocal() as db:
        seed_exercises(db)
    yield


app = FastAPI(title="ThenicsAI API", version="0.1.0", lifespan=lifespan)
origins = [s.strip() for s in os.getenv("CORS_ORIGINS", "http://localhost:3000").split(",") if s.strip()]
app.add_middleware(CORSMiddleware, allow_origins=origins, allow_methods=["GET", "POST", "PUT", "DELETE"], allow_headers=["Authorization", "Content-Type"])
DB = Annotated[Session, Depends(get_db)]
UserId = Annotated[str, Depends(current_user_id)]


class ProfileInput(BaseModel):
    display_name: str = Field(min_length=1, max_length=100)
    goal: str = Field(pattern="^(Build strength|General fitness|Improve endurance)$")
    level: str = Field(pattern="^(Beginner|Intermediate|Advanced)$")
    equipment: str = Field(max_length=60, default="None")


class PlanInput(BaseModel):
    template_id: str


class SessionInput(BaseModel):
    exercise_id: str
    reps: int = Field(ge=0, le=1000)
    duration_seconds: int = Field(ge=0, le=7200)


def profile_dict(p: Profile):
    return {"user_id": p.user_id, "display_name": p.display_name, "goal": p.goal, "level": p.level, "equipment": p.equipment}


def plan_dict(p: Plan):
    return {"id": p.id, "template_id": p.template_id, "name": p.name, "status": p.status, "created_at": p.created_at.isoformat()}


def session_dict(s: WorkoutSession):
    return {"id": s.id, "exercise_id": s.exercise_id, "reps": s.reps, "duration_seconds": s.duration_seconds, "created_at": s.created_at.isoformat(), "entry_method": s.entry_method}


@app.get("/health")
def health():
    return {"status": "ok", "service": "thenicsai-api"}


@app.get("/v1/exercises")
def exercises(db: DB):
    items = db.scalars(select(Exercise).order_by(Exercise.name)).all()
    return {"items": [exercise_dict(e) for e in items], "data_status": "illustrative_catalog_not_validated_training_prescriptions"}


@app.get("/v1/templates")
def templates():
    return {"items": TEMPLATES, "data_status": "illustrative_templates_not_prescriptions"}


@app.get("/v1/profile")
def get_profile(user_id: UserId, db: DB):
    p = db.get(Profile, user_id)
    if p is None:
        p = Profile(user_id=user_id)
        db.add(p)
        db.commit()
    return profile_dict(p)


@app.put("/v1/profile")
def put_profile(body: ProfileInput, user_id: UserId, db: DB):
    p = db.get(Profile, user_id)
    if p is None:
        p = Profile(user_id=user_id)
        db.add(p)
    for field, value in body.model_dump().items():
        setattr(p, field, value)
    db.commit()
    return profile_dict(p)


@app.get("/v1/plans")
def get_plans(user_id: UserId, db: DB):
    rows = db.scalars(select(Plan).where(Plan.user_id == user_id).order_by(Plan.created_at.desc())).all()
    return {"items": [plan_dict(p) for p in rows]}


@app.post("/v1/plans", status_code=201)
def create_plan(body: PlanInput, user_id: UserId, db: DB):
    template = next((t for t in TEMPLATES if t["id"] == body.template_id), None)
    if template is None:
        raise HTTPException(404, "Unknown plan template")
    row = Plan(user_id=user_id, template_id=template["id"], name=template["name"])
    db.add(row)
    db.commit()
    return plan_dict(row)


@app.get("/v1/sessions")
def sessions(user_id: UserId, db: DB):
    items = db.scalars(select(WorkoutSession).where(WorkoutSession.user_id == user_id).order_by(WorkoutSession.created_at.desc()).limit(100)).all()
    return {"items": [session_dict(s) for s in items]}


@app.post("/v1/sessions", status_code=201)
def add_session(body: SessionInput, user_id: UserId, db: DB):
    if db.get(Exercise, body.exercise_id) is None:
        raise HTTPException(404, "Unknown exercise")
    row = WorkoutSession(user_id=user_id, exercise_id=body.exercise_id, reps=body.reps, duration_seconds=body.duration_seconds, entry_method="manual")
    db.add(row)
    db.commit()
    return session_dict(row)


@app.get("/v1/billing/status")
def billing(user_id: UserId, db: DB):
    return billing_status(db, user_id)


@app.post("/v1/billing/refresh")
def billing_refresh(user_id: UserId, db: DB):
    return sync_billing(db, user_id)


@app.post("/v1/webhooks/revenuecat")
def revenuecat_webhook(request_body: dict, db: DB, authorization: Annotated[str | None, Header()] = None):
    expected = os.getenv("REVENUECAT_WEBHOOK_TOKEN", "")
    if not expected or not authorization or not hmac.compare_digest(authorization, f"Bearer {expected}"):
        raise HTTPException(401, "Unauthorized webhook")
    event = request_body.get("event", {})
    event_id, user_id = event.get("id"), event.get("app_user_id")
    if not isinstance(event_id, str) or not isinstance(user_id, str):
        # TRANSFER and other special event types need a separate identity reconciliation flow.
        raise HTTPException(422, "Webhook missing event identity; investigate manually")
    if db.get(BillingEvent, event_id):
        return {"duplicate": True}
    # Reconcile server-side with RevenueCat, instead of trusting webhook product/price fields.
    sync_billing(db, user_id)
    db.add(BillingEvent(event_id=event_id, user_id=user_id))
    db.commit()
    return {"received": True}


@app.delete("/v1/account")
def delete_account(user_id: UserId, db: DB):
    """Delete app data + auth account. Requires Supabase service role on server ONLY."""
    url = os.getenv("SUPABASE_URL", "").rstrip("/")
    admin_key = os.getenv("SUPABASE_SERVICE_ROLE_KEY", "")
    if not url or not admin_key:
        raise HTTPException(503, "Account deletion is not configured; contact support")
    # Only authenticated users can invoke this, and only for their own verified UID.
    try:
        resp = httpx.delete(f"{url}/auth/v1/admin/users/{user_id}", headers={"apikey": admin_key, "Authorization": f"Bearer {admin_key}"}, timeout=12)
        resp.raise_for_status()
    except (httpx.RequestError, httpx.HTTPStatusError):
        raise HTTPException(502, "Could not complete account deletion")
    db.query(WorkoutSession).filter(WorkoutSession.user_id == user_id).delete()
    db.query(Plan).filter(Plan.user_id == user_id).delete()
    db.query(Profile).filter(Profile.user_id == user_id).delete()
    from .models import Subscription
    db.query(Subscription).filter(Subscription.user_id == user_id).delete()
    db.commit()
    return {"deleted": True, "note": "Review any additional external billing/support data retention separately"}
