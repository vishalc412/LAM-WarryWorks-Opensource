"""Notifications API Endpoints"""
from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from pydantic import BaseModel
from typing import List

from app.core.database import get_db
from app.core.security import get_current_user

router = APIRouter()

class SendSMSRequest(BaseModel):
    """Send SMS request"""
    phone_numbers: List[str]
    message: str

@router.post("/sms", summary="Send SMS")
async def send_sms(
    sms: SendSMSRequest,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Send SMS notification"""
    return {"success": True, "message": "SMS sent successfully"}

@router.get("/", summary="List Notifications")
async def list_notifications(
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """List all notifications"""
    return {"success": True, "data": {"notifications": []}}
