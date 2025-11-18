"""
Authentication API Endpoints
"""

from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy.ext.asyncio import AsyncSession
from pydantic import BaseModel, EmailStr
from typing import Optional
from datetime import timedelta

from app.core.database import get_db
from app.core.security import (
    create_access_token,
    create_refresh_token,
    decode_token,
    hash_password,
    verify_password,
    get_current_user
)
from app.core.config import settings
from app.core.exceptions import AuthenticationException

router = APIRouter()


# Request/Response Models
class LoginRequest(BaseModel):
    """Login request model"""
    username: str
    password: str

    class Config:
        json_schema_extra = {
            "example": {
                "username": "admin@warryworks.com",
                "password": "Admin@123"
            }
        }


class TokenResponse(BaseModel):
    """Token response model"""
    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    expires_in: int


class RefreshTokenRequest(BaseModel):
    """Refresh token request"""
    refresh_token: str


class ChangePasswordRequest(BaseModel):
    """Change password request"""
    old_password: str
    new_password: str


class ForgotPasswordRequest(BaseModel):
    """Forgot password request"""
    email: EmailStr


class ResetPasswordRequest(BaseModel):
    """Reset password request"""
    token: str
    new_password: str


class OTPVerifyRequest(BaseModel):
    """OTP verification request"""
    phone: str
    otp: str


# Endpoints

@router.post(
    "/login",
    response_model=TokenResponse,
    summary="User Login",
    description="Authenticate user with username/email and password"
)
async def login(
    login_data: LoginRequest,
    db: AsyncSession = Depends(get_db)
):
    """
    Login endpoint

    - **username**: Email or phone number
    - **password**: User password

    Returns JWT access token and refresh token
    """

    # TODO: Implement actual user authentication from database
    # For now, return dummy tokens for demonstration

    # Simulate user authentication
    if login_data.username != "admin@warryworks.com" or login_data.password != "Admin@123":
        raise AuthenticationException(message="Invalid username or password")

    # Create access token
    access_token = create_access_token(
        data={
            "sub": "user-123",
            "email": login_data.username,
            "role": "admin",
            "permissions": ["all"]
        }
    )

    # Create refresh token
    refresh_token = create_refresh_token(
        data={"sub": "user-123"}
    )

    return TokenResponse(
        access_token=access_token,
        refresh_token=refresh_token,
        expires_in=settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60
    )


@router.post(
    "/refresh",
    response_model=TokenResponse,
    summary="Refresh Access Token",
    description="Get new access token using refresh token"
)
async def refresh_token(
    refresh_data: RefreshTokenRequest,
    db: AsyncSession = Depends(get_db)
):
    """
    Refresh access token

    - **refresh_token**: Valid refresh token

    Returns new access token
    """

    # Verify refresh token
    payload = decode_token(refresh_data.refresh_token)

    if payload.get("type") != "refresh":
        raise AuthenticationException(message="Invalid token type")

    user_id = payload.get("sub")

    # Create new access token
    access_token = create_access_token(
        data={
            "sub": user_id,
            "email": "user@example.com",
            "role": "user"
        }
    )

    return TokenResponse(
        access_token=access_token,
        refresh_token=refresh_data.refresh_token,
        expires_in=settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60
    )


@router.post(
    "/logout",
    summary="User Logout",
    description="Logout user and invalidate tokens"
)
async def logout(
    current_user: dict = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """
    Logout endpoint

    Invalidates the current user's tokens
    """

    # TODO: Implement token blacklisting in Redis
    # For now, just return success

    return {
        "success": True,
        "message": "Logged out successfully"
    }


@router.post(
    "/change-password",
    summary="Change Password",
    description="Change user password"
)
async def change_password(
    password_data: ChangePasswordRequest,
    current_user: dict = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """
    Change password endpoint

    - **old_password**: Current password
    - **new_password**: New password
    """

    # TODO: Implement actual password change logic
    # 1. Verify old password
    # 2. Hash new password
    # 3. Update in database

    return {
        "success": True,
        "message": "Password changed successfully"
    }


@router.post(
    "/forgot-password",
    summary="Forgot Password",
    description="Request password reset link"
)
async def forgot_password(
    forgot_data: ForgotPasswordRequest,
    db: AsyncSession = Depends(get_db)
):
    """
    Forgot password endpoint

    - **email**: User email address

    Sends password reset link to email
    """

    # TODO: Implement forgot password logic
    # 1. Check if user exists
    # 2. Generate reset token
    # 3. Send email with reset link

    return {
        "success": True,
        "message": "Password reset link sent to email"
    }


@router.post(
    "/reset-password",
    summary="Reset Password",
    description="Reset password using token"
)
async def reset_password(
    reset_data: ResetPasswordRequest,
    db: AsyncSession = Depends(get_db)
):
    """
    Reset password endpoint

    - **token**: Reset token from email
    - **new_password**: New password
    """

    # TODO: Implement reset password logic
    # 1. Verify reset token
    # 2. Hash new password
    # 3. Update in database

    return {
        "success": True,
        "message": "Password reset successfully"
    }


@router.post(
    "/send-otp",
    summary="Send OTP",
    description="Send OTP to phone number"
)
async def send_otp(
    phone: str,
    db: AsyncSession = Depends(get_db)
):
    """
    Send OTP endpoint

    - **phone**: Phone number

    Sends OTP via SMS
    """

    # TODO: Implement OTP sending logic
    # 1. Generate OTP
    # 2. Store in Redis with expiry
    # 3. Send via SMS

    return {
        "success": True,
        "message": "OTP sent successfully",
        "expires_in": 300  # 5 minutes
    }


@router.post(
    "/verify-otp",
    summary="Verify OTP",
    description="Verify OTP for phone number"
)
async def verify_otp(
    otp_data: OTPVerifyRequest,
    db: AsyncSession = Depends(get_db)
):
    """
    Verify OTP endpoint

    - **phone**: Phone number
    - **otp**: OTP code

    Verifies OTP and returns token if valid
    """

    # TODO: Implement OTP verification logic
    # 1. Retrieve OTP from Redis
    # 2. Verify OTP
    # 3. Generate token

    return {
        "success": True,
        "message": "OTP verified successfully",
        "verified": True
    }


@router.get(
    "/me",
    summary="Get Current User",
    description="Get current authenticated user details"
)
async def get_me(
    current_user: dict = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """
    Get current user endpoint

    Returns authenticated user's profile
    """

    # TODO: Fetch complete user details from database
    # For now, return current_user from token

    return {
        "success": True,
        "data": current_user
    }
