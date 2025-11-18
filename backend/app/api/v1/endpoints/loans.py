"""
Loan Management API Endpoints
"""

from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession
from pydantic import BaseModel
from typing import Optional
from uuid import UUID
from decimal import Decimal
from datetime import date

from app.core.database import get_db
from app.core.security import get_current_user

router = APIRouter()


class LoanDisbursementRequest(BaseModel):
    """Loan disbursement request"""
    application_id: UUID
    disbursement_amount: Decimal
    disbursement_date: Optional[date] = None
    bank_account: str
    ifsc_code: str


class PrepaymentRequest(BaseModel):
    """Prepayment request"""
    prepayment_amount: Decimal
    prepayment_date: date


@router.post("/disburse", summary="Disburse Loan")
async def disburse_loan(
    disbursement: LoanDisbursementRequest,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Disburse approved loan"""
    # TODO: Implement disbursement logic
    return {
        "success": True,
        "message": "Loan disbursed successfully",
        "data": {
            "loan_id": "uuid",
            "loan_account_number": "LN2025110001",
            "transaction_id": "TXN123456"
        }
    }


@router.get("/", summary="List Loans")
async def list_loans(
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    status: Optional[str] = Query(None),
    customer_id: Optional[UUID] = Query(None),
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """List all loans with filters"""
    return {"success": True, "data": {"loans": [], "total": 0}}


@router.get("/{loan_id}", summary="Get Loan Details")
async def get_loan(
    loan_id: UUID,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Get detailed loan information"""
    return {
        "success": True,
        "data": {
            "loan_id": loan_id,
            "loan_account_number": "LN2025110001",
            "customer": {},
            "outstanding_amount": 450000,
            "next_emi_date": "2025-12-05",
            "emi_amount": 15000
        }
    }


@router.get("/{loan_id}/schedule", summary="Get Repayment Schedule")
async def get_repayment_schedule(
    loan_id: UUID,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Get loan repayment schedule"""
    return {
        "success": True,
        "data": {
            "loan_id": loan_id,
            "schedule": [
                {
                    "emi_number": 1,
                    "due_date": "2025-12-05",
                    "emi_amount": 15000,
                    "principal": 10000,
                    "interest": 5000,
                    "outstanding": 490000,
                    "status": "paid"
                }
            ]
        }
    }


@router.post("/{loan_id}/prepayment", summary="Request Prepayment")
async def request_prepayment(
    loan_id: UUID,
    prepayment: PrepaymentRequest,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Request loan prepayment"""
    # TODO: Calculate prepayment charges
    return {
        "success": True,
        "data": {
            "prepayment_amount": 100000,
            "prepayment_charges": 2000,
            "total_amount": 102000
        }
    }


@router.post("/{loan_id}/foreclose", summary="Foreclose Loan")
async def foreclose_loan(
    loan_id: UUID,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Foreclose loan"""
    return {
        "success": True,
        "data": {
            "foreclosure_amount": 450000,
            "foreclosure_charges": 9000,
            "total_amount": 459000
        }
    }


@router.get("/{loan_id}/statement", summary="Get Loan Statement")
async def get_loan_statement(
    loan_id: UUID,
    from_date: Optional[date] = Query(None),
    to_date: Optional[date] = Query(None),
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Generate loan statement"""
    return {
        "success": True,
        "data": {
            "loan_account_number": "LN2025110001",
            "statement_url": "https://...",
            "transactions": []
        }
    }
