from __future__ import annotations

from fastapi import APIRouter, Depends, HTTPException, status

from ..api.deps import get_db
from ..schemas.auth import LoginRequest, RegisterRequest, Token, TokenRefresh
from ..schemas.common import ApiResponse, Message
from ..services.auth import AuthService

router = APIRouter(prefix="/auth", tags=["auth"])


@router.post("/register", response_model=ApiResponse[Token], status_code=status.HTTP_201_CREATED)
def register(payload: RegisterRequest, db=Depends(get_db)):
    service = AuthService(db)
    user = service.register_user(email=payload.email, phone=payload.phone, password=payload.password, full_name=payload.full_name)
    access_token, refresh_token, expires_in = service.create_tokens(user)
    return ApiResponse(
        data=Token(access_token=access_token, refresh_token=refresh_token, expires_in=expires_in),
    )


@router.post("/login", response_model=ApiResponse[Token])
def login(payload: LoginRequest, db=Depends(get_db)):
    service = AuthService(db)
    user = service.authenticate(payload.username, payload.password)
    access_token, refresh_token, expires_in = service.create_tokens(user)
    return ApiResponse(
        data=Token(access_token=access_token, refresh_token=refresh_token, expires_in=expires_in),
    )


@router.post("/refresh", response_model=ApiResponse[Token])
def refresh(payload: TokenRefresh, db=Depends(get_db)):
    service = AuthService(db)
    access_token, refresh_token, expires_in = service.refresh_tokens(payload.refresh_token)
    return ApiResponse(
        data=Token(access_token=access_token, refresh_token=refresh_token, expires_in=expires_in),
    )


@router.post("/logout", response_model=Message)
def logout(payload: TokenRefresh, db=Depends(get_db)):
    service = AuthService(db)
    service.revoke_refresh_token(payload.refresh_token)
    return Message(message="Logged out")

