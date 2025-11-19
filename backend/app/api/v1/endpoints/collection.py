"""Collection Management API Endpoints"""
from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession
from pydantic import BaseModel
from uuid import UUID
from decimal import Decimal
from datetime import date
from typing import Optional

from app.core.database import get_db
from app.core.security import get_current_user

router = APIRouter()

class PTRecordRequest(BaseModel):
    """Promise to Pay record"""
    loan_id: UUID
    promised_amount: Decimal
    promised_date: date
    remarks: Optional[str] = None

@router.get("/cases", summary="List Collection Cases")
async def list_collection_cases(
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    dpd_bucket: Optional[str] = Query(None),
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """List all collection cases"""
    return {"success": True, "data": {"cases": [], "total": 0}}

@router.get("/cases/{case_id}", summary="Get Collection Case")
async def get_collection_case(
    case_id: UUID,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Get collection case details"""
    return {"success": True, "data": {}}

@router.post("/ptp", summary="Record Promise to Pay")
async def record_ptp(
    ptp: PTRecordRequest,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Record customer promise to pay"""
    return {"success": True, "message": "PTP recorded successfully"}

@router.post("/call-log", summary="Add Call Log")
async def add_call_log(
    loan_id: UUID,
    remarks: str,
    contact_result: str,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Add collection call log"""
    return {"success": True}

@router.get("/dashboard", summary="Collection Dashboard")
async def collection_dashboard(
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Get collection dashboard metrics"""
    return {
        "success": True,
        "data": {
            "total_overdue": 10000000,
            "bucket_0_30": 5000000,
            "bucket_31_60": 3000000,
            "bucket_61_90": 2000000,
            "collection_efficiency": 85.5
        }
    }
