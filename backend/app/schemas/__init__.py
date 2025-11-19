"""
Pydantic models for request/response validation
"""

from pydantic import BaseModel, EmailStr, Field, validator
from typing import Optional, List
from datetime import date, datetime
from decimal import Decimal
from uuid import UUID
from enum import Enum


# Enums
class GenderType(str, Enum):
    male = "male"
    female = "female"
    other = "other"


class CustomerStatus(str, Enum):
    active = "active"
    inactive = "inactive"
    blocked = "blocked"


class KYCStatus(str, Enum):
    pending = "pending"
    verified = "verified"
    rejected = "rejected"
    expired = "expired"


class LoanStatus(str, Enum):
    pending_disbursement = "pending_disbursement"
    active = "active"
    overdue = "overdue"
    closed = "closed"
    written_off = "written_off"


class PaymentMode(str, Enum):
    cash = "cash"
    cheque = "cheque"
    online = "online"
    neft = "neft"
    rtgs = "rtgs"
    imps = "imps"
    upi = "upi"
    nach = "nach"


# Base Models
class TimestampMixin(BaseModel):
    """Mixin for timestamp fields"""
    created_at: Optional[datetime] = None
    updated_at: Optional[datetime] = None


# Customer Models
class CustomerBase(BaseModel):
    """Base customer fields"""
    first_name: str = Field(..., min_length=1, max_length=100)
    middle_name: Optional[str] = Field(None, max_length=100)
    last_name: str = Field(..., min_length=1, max_length=100)
    date_of_birth: date
    gender: GenderType
    email: Optional[EmailStr] = None
    phone: str = Field(..., regex=r'^\d{10}$')
    alternate_phone: Optional[str] = Field(None, regex=r'^\d{10}$')
    pan: Optional[str] = Field(None, regex=r'^[A-Z]{5}[0-9]{4}[A-Z]$')
    aadhaar: Optional[str] = Field(None, regex=r'^\d{12}$')
    occupation: Optional[str] = Field(None, max_length=100)
    monthly_income: Optional[Decimal] = Field(None, gt=0)
    company_name: Optional[str] = Field(None, max_length=200)

    @validator('date_of_birth')
    def validate_age(cls, v):
        """Validate customer is at least 18 years old"""
        from datetime import date
        today = date.today()
        age = today.year - v.year - ((today.month, today.day) < (v.month, v.day))
        if age < 18:
            raise ValueError('Customer must be at least 18 years old')
        if age > 100:
            raise ValueError('Invalid date of birth')
        return v


class CustomerCreate(CustomerBase):
    """Customer creation request"""
    pass


class CustomerUpdate(BaseModel):
    """Customer update request - all fields optional"""
    first_name: Optional[str] = Field(None, min_length=1, max_length=100)
    middle_name: Optional[str] = Field(None, max_length=100)
    last_name: Optional[str] = Field(None, min_length=1, max_length=100)
    email: Optional[EmailStr] = None
    phone: Optional[str] = Field(None, regex=r'^\d{10}$')
    alternate_phone: Optional[str] = Field(None, regex=r'^\d{10}$')
    occupation: Optional[str] = Field(None, max_length=100)
    monthly_income: Optional[Decimal] = Field(None, gt=0)
    company_name: Optional[str] = Field(None, max_length=200)


class CustomerResponse(CustomerBase, TimestampMixin):
    """Customer response model"""
    customer_id: UUID
    customer_code: str
    kyc_status: KYCStatus
    customer_status: CustomerStatus
    cibil_score: Optional[int] = None

    class Config:
        from_attributes = True


# Loan Application Models
class LoanApplicationCreate(BaseModel):
    """Loan application creation"""
    customer_id: UUID
    product_id: UUID
    loan_amount: Decimal = Field(..., gt=0)
    tenure_months: int = Field(..., ge=6, le=360)
    purpose: Optional[str] = Field(None, max_length=255)


class LoanApplicationResponse(TimestampMixin):
    """Loan application response"""
    application_id: UUID
    application_number: str
    customer_id: UUID
    product_id: UUID
    loan_amount: Decimal
    tenure_months: int
    application_status: str
    emi_amount: Optional[Decimal] = None

    class Config:
        from_attributes = True


# Payment Models
class PaymentCreate(BaseModel):
    """Payment creation"""
    loan_id: UUID
    payment_amount: Decimal = Field(..., gt=0)
    payment_mode: PaymentMode
    transaction_id: Optional[str] = Field(None, max_length=255)
    remarks: Optional[str] = None


class PaymentResponse(TimestampMixin):
    """Payment response"""
    payment_id: UUID
    payment_reference: str
    loan_id: UUID
    payment_amount: Decimal
    payment_mode: PaymentMode
    payment_status: str

    class Config:
        from_attributes = True


# Common Response Models
class SuccessResponse(BaseModel):
    """Standard success response"""
    success: bool = True
    message: str
    data: Optional[dict] = None


class ErrorResponse(BaseModel):
    """Standard error response"""
    success: bool = False
    error: dict
    timestamp: datetime


class PaginatedResponse(BaseModel):
    """Paginated list response"""
    success: bool = True
    data: dict
    total: int
    skip: int
    limit: int
