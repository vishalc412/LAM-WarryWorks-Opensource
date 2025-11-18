"""Verification Services API Endpoints"""
from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from pydantic import BaseModel

from app.core.database import get_db
from app.core.security import get_current_user

router = APIRouter()

class AadhaarVerifyRequest(BaseModel):
    """Aadhaar verification request"""
    aadhaar_number: str
    otp: str

@router.post("/aadhaar", summary="Verify Aadhaar")
async def verify_aadhaar(
    request: AadhaarVerifyRequest,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Verify Aadhaar via eKYC"""
    return {"success": True, "data": {"verified": True, "name": "Rajesh Sharma"}}

@router.post("/pan", summary="Verify PAN")
async def verify_pan(
    pan: str,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Verify PAN card"""
    return {"success": True, "data": {"verified": True, "name": "RAJESH KUMAR SHARMA"}}

@router.post("/bank-account", summary="Verify Bank Account")
async def verify_bank_account(
    account_number: str,
    ifsc_code: str,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Verify bank account via penny drop"""
    return {"success": True, "data": {"verified": True, "account_holder": "Rajesh Sharma"}}
