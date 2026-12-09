"""Authenticate Supabase access tokens server-side; never trust a user-id header."""
import os
from typing import Annotated
import httpx
from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

bearer = HTTPBearer(auto_error=False)


def current_user_id(credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(bearer)]) -> str:
    url = os.getenv("SUPABASE_URL", "").rstrip("/")
    anon = os.getenv("SUPABASE_ANON_KEY", "")
    if not credentials or credentials.scheme.lower() != "bearer":
        raise HTTPException(401, "Sign in is required")
    if not url or not anon or "YOUR_PROJECT" in url:
        raise HTTPException(503, "Supabase authentication is not configured")
    try:
        response = httpx.get(
            f"{url}/auth/v1/user",
            headers={"apikey": anon, "Authorization": f"Bearer {credentials.credentials}"},
            timeout=8.0,
        )
        if response.status_code != 200:
            raise HTTPException(401, "Invalid or expired access token")
        data = response.json()
        user_id = data.get("id")
        if not isinstance(user_id, str) or not user_id:
            raise HTTPException(401, "No authenticated user")
        return user_id
    except httpx.RequestError:
        raise HTTPException(503, "Authentication service unavailable")
