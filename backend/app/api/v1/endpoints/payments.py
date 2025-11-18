"""Payment Processing API Endpoints"""

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from pydantic import BaseModel
from uuid import UUID
from decimal import Decimal

from app.core.database import get_db
from app.core.security import get_current_user

router = APIRouter()


class PaymentCreate(BaseModel):
    """Payment creation model"""
    loan_id: UUID
    payment_amount: Decimal
    payment_mode: str
    transaction_id: Optional[str] = None


@router.post("/", summary="Record Payment")
async def record_payment(
    payment: PaymentCreate,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Record manual payment"""
    return {
        "success": True,
        "data": {"payment_id": "uuid", "receipt_url": "https://..."}
    }


@router.post("/online", summary="Process Online Payment")
async def process_online_payment(
    loan_id: UUID,
    amount: Decimal,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Initiate online payment via gateway"""
    return {
        "success": True,
        "data": {
            "payment_url": "https://razorpay.com/...",
            "order_id": "order_123"
        }
    }


@router.post("/webhook/razorpay", summary="Razorpay Webhook")
async def razorpay_webhook(
    payload: dict,
    db: AsyncSession = Depends(get_db)
):
    """Handle Razorpay payment webhook"""
    # TODO: Verify signature and process payment
    return {"success": True}


@router.get("/{payment_id}", summary="Get Payment Details")
async def get_payment(
    payment_id: UUID,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Get payment details"""
    return {"success": True, "data": {}}


@router.get("/{payment_id}/receipt", summary="Generate Receipt")
async def generate_receipt(
    payment_id: UUID,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Generate payment receipt"""
    return {"success": True, "data": {"receipt_url": "https://..."}}
