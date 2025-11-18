"""
Customer Management API Endpoints
"""

from fastapi import APIRouter, Depends, Query, Path
from sqlalchemy.ext.asyncio import AsyncSession
from pydantic import BaseModel, EmailStr
from typing import Optional, List
from datetime import date
from uuid import UUID

from app.core.database import get_db
from app.core.security import get_current_user

router = APIRouter()


# Request/Response Models
class AddressCreate(BaseModel):
    """Address creation model"""
    address_type: str
    address_line1: str
    address_line2: Optional[str] = None
    landmark: Optional[str] = None
    city: str
    state: str
    pincode: str
    is_primary: bool = False


class CustomerCreate(BaseModel):
    """Customer creation model"""
    first_name: str
    middle_name: Optional[str] = None
    last_name: str
    date_of_birth: date
    gender: str
    email: Optional[EmailStr] = None
    phone: str
    alternate_phone: Optional[str] = None
    pan: Optional[str] = None
    aadhaar: Optional[str] = None
    occupation: Optional[str] = None
    monthly_income: Optional[float] = None
    company_name: Optional[str] = None

    class Config:
        json_schema_extra = {
            "example": {
                "first_name": "Rajesh",
                "middle_name": "Kumar",
                "last_name": "Sharma",
                "date_of_birth": "1985-05-15",
                "gender": "male",
                "email": "rajesh.sharma@email.com",
                "phone": "9876543211",
                "pan": "ABCDE1234F",
                "aadhaar": "123456789012",
                "occupation": "Salaried",
                "monthly_income": 75000,
                "company_name": "Tech Corp Pvt Ltd"
            }
        }


class CustomerUpdate(BaseModel):
    """Customer update model"""
    first_name: Optional[str] = None
    middle_name: Optional[str] = None
    last_name: Optional[str] = None
    email: Optional[EmailStr] = None
    phone: Optional[str] = None
    alternate_phone: Optional[str] = None
    occupation: Optional[str] = None
    monthly_income: Optional[float] = None
    company_name: Optional[str] = None


class CustomerResponse(BaseModel):
    """Customer response model"""
    customer_id: UUID
    customer_code: str
    first_name: str
    middle_name: Optional[str]
    last_name: str
    email: Optional[str]
    phone: str
    kyc_status: str
    customer_status: str


# Endpoints

@router.post(
    "/",
    summary="Create Customer",
    description="Register a new customer in the system"
)
async def create_customer(
    customer: CustomerCreate,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """
    Create a new customer

    - **first_name**: Customer first name
    - **last_name**: Customer last name
    - **phone**: Mobile number
    - **email**: Email address
    - **pan**: PAN card number
    - **aadhaar**: Aadhaar number
    """

    # TODO: Implement customer creation logic
    # 1. Validate input data
    # 2. Check for duplicates (PAN, Aadhaar, Phone)
    # 3. Generate customer code
    # 4. Create customer record
    # 5. Initiate KYC verification

    return {
        "success": True,
        "message": "Customer created successfully",
        "data": {
            "customer_id": "uuid-here",
            "customer_code": "CUST0001"
        }
    }


@router.get(
    "/",
    summary="List Customers",
    description="Get paginated list of customers with filters"
)
async def list_customers(
    skip: int = Query(0, ge=0, description="Number of records to skip"),
    limit: int = Query(20, ge=1, le=100, description="Number of records to return"),
    search: Optional[str] = Query(None, description="Search by name, phone, email, customer code"),
    status: Optional[str] = Query(None, description="Filter by customer status"),
    kyc_status: Optional[str] = Query(None, description="Filter by KYC status"),
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """
    List all customers with pagination and filters

    - **skip**: Pagination offset
    - **limit**: Number of records per page (max 100)
    - **search**: Search query
    - **status**: Filter by customer status
    - **kyc_status**: Filter by KYC status
    """

    # TODO: Implement customer listing logic
    # 1. Build query with filters
    # 2. Apply pagination
    # 3. Return results

    return {
        "success": True,
        "data": {
            "customers": [],
            "total": 0,
            "skip": skip,
            "limit": limit
        }
    }


@router.get(
    "/{customer_id}",
    summary="Get Customer Details",
    description="Get detailed customer information"
)
async def get_customer(
    customer_id: UUID = Path(..., description="Customer UUID"),
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """
    Get customer details by ID

    Returns complete customer information including:
    - Personal details
    - Contact information
    - KYC status
    - CIBIL score
    - Addresses
    """

    # TODO: Implement get customer logic
    # 1. Fetch customer from database
    # 2. Include related data (addresses, etc.)
    # 3. Return customer details

    return {
        "success": True,
        "data": {
            "customer_id": customer_id,
            "customer_code": "CUST0001",
            "first_name": "Rajesh",
            "last_name": "Sharma",
            # ... other fields
        }
    }


@router.put(
    "/{customer_id}",
    summary="Update Customer",
    description="Update customer information"
)
async def update_customer(
    customer_id: UUID,
    customer: CustomerUpdate,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """
    Update customer details

    Only provided fields will be updated
    """

    # TODO: Implement customer update logic
    # 1. Fetch customer
    # 2. Validate updates
    # 3. Update database
    # 4. Return updated customer

    return {
        "success": True,
        "message": "Customer updated successfully"
    }


@router.delete(
    "/{customer_id}",
    summary="Delete Customer",
    description="Soft delete a customer"
)
async def delete_customer(
    customer_id: UUID,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """
    Delete customer (soft delete)

    Customer will be marked as deleted but not removed from database
    """

    # TODO: Implement soft delete logic
    # 1. Check if customer has active loans
    # 2. Mark as deleted
    # 3. Return success

    return {
        "success": True,
        "message": "Customer deleted successfully"
    }


@router.get(
    "/{customer_id}/360",
    summary="Customer 360 View",
    description="Get comprehensive customer view with all related data"
)
async def customer_360(
    customer_id: UUID,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """
    Customer 360 view

    Returns:
    - Customer details
    - All loan applications
    - Active loans
    - Payment history
    - Communication history
    - Documents
    """

    # TODO: Implement customer 360 view
    # Aggregate all customer-related data

    return {
        "success": True,
        "data": {
            "customer": {},
            "loans": [],
            "applications": [],
            "payments": [],
            "documents": [],
            "communications": []
        }
    }


@router.get(
    "/{customer_id}/loans",
    summary="Get Customer Loans",
    description="Get all loans for a customer"
)
async def get_customer_loans(
    customer_id: UUID,
    status: Optional[str] = Query(None, description="Filter by loan status"),
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """
    Get customer loans

    Returns all loans (active, closed, etc.) for the customer
    """

    # TODO: Implement get customer loans logic

    return {
        "success": True,
        "data": {
            "loans": [],
            "total_active_loans": 0,
            "total_outstanding": 0
        }
    }


@router.post(
    "/{customer_id}/addresses",
    summary="Add Customer Address",
    description="Add new address for customer"
)
async def add_customer_address(
    customer_id: UUID,
    address: AddressCreate,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """
    Add customer address

    - **address_type**: permanent, current, office
    - **address_line1**: Street address
    - **city**: City name
    - **state**: State name
    - **pincode**: PIN code
    """

    # TODO: Implement add address logic

    return {
        "success": True,
        "message": "Address added successfully"
    }


@router.get(
    "/{customer_id}/cibil",
    summary="Get CIBIL Score",
    description="Fetch latest CIBIL score for customer"
)
async def get_customer_cibil(
    customer_id: UUID,
    refresh: bool = Query(False, description="Fetch fresh CIBIL report"),
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """
    Get customer CIBIL score

    - **refresh**: If True, fetches fresh report from CIBIL
    """

    # TODO: Implement CIBIL fetch logic
    # 1. Check if recent score exists (< 30 days)
    # 2. If refresh=True or no recent score, fetch from CIBIL API
    # 3. Store and return score

    return {
        "success": True,
        "data": {
            "cibil_score": 750,
            "fetched_at": "2025-11-18T10:00:00Z",
            "report_url": "https://..."
        }
    }
