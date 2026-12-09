"""Reconcile paid access with RevenueCat's server API, never from client assertions."""
from datetime import datetime, timezone
import os
from urllib.parse import quote
import httpx
from fastapi import HTTPException
from sqlalchemy.orm import Session
from .models import Subscription, utc_now


def ensure_aware(value):
    return value.replace(tzinfo=timezone.utc) if value and value.tzinfo is None else value


def billing_status(db: Session, user_id: str) -> dict:
    sub = db.get(Subscription, user_id)
    expires = ensure_aware(sub.expires_at) if sub else None
    active = bool(sub and sub.active and (not expires or expires > utc_now()))
    return {"plan": "pro" if active else "free", "is_pro": active, "expires_at": expires.isoformat() if expires else None, "source": "revenuecat_server" if sub else "no_record"}


def sync_billing(db: Session, user_id: str) -> dict:
    secret = os.getenv("REVENUECAT_SECRET_KEY", "")
    if not secret:
        raise HTTPException(503, "RevenueCat server API is not configured")
    try:
        response = httpx.get(
            "https://api.revenuecat.com/v1/subscribers/" + quote(user_id, safe=""),
            headers={"Authorization": f"Bearer {secret}", "Accept": "application/json"},
            timeout=10,
        )
        response.raise_for_status()
        customer = response.json().get("subscriber", {})
    except (httpx.RequestError, httpx.HTTPStatusError, ValueError):
        raise HTTPException(502, "Unable to verify store entitlements")
    entitlement_id = os.getenv("REVENUECAT_ENTITLEMENT_ID", "thenics_pro")
    item = customer.get("entitlements", {}).get(entitlement_id)
    expiration = None
    active = False
    if isinstance(item, dict):
        raw = item.get("expires_date")
        if raw:
            try:
                expiration = datetime.fromisoformat(raw.replace("Z", "+00:00"))
            except ValueError:
                raise HTTPException(502, "Unrecognized subscription expiry from billing provider")
        # Non-expiring entitlements (if configured) are active; expiring ones must still be valid.
        active = expiration is None or expiration > utc_now()
    sub = db.get(Subscription, user_id)
    if sub is None:
        sub = Subscription(user_id=user_id)
        db.add(sub)
    sub.active = active
    sub.expires_at = expiration
    sub.synced_at = utc_now()
    db.commit()
    return billing_status(db, user_id)
