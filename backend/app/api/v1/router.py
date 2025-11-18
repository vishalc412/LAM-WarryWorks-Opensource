"""
API V1 Router - Main router combining all module routers
"""

from fastapi import APIRouter

from app.api.v1.endpoints import (
    auth,
    customers,
    loan_applications,
    loans,
    payments,
    collection,
    users,
    reports,
    notifications,
    documents,
    verifications
)

api_router = APIRouter()

# Include all module routers
api_router.include_router(
    auth.router,
    prefix="/auth",
    tags=["Authentication"]
)

api_router.include_router(
    customers.router,
    prefix="/customers",
    tags=["Customers"]
)

api_router.include_router(
    loan_applications.router,
    prefix="/loan-applications",
    tags=["Loan Applications"]
)

api_router.include_router(
    loans.router,
    prefix="/loans",
    tags=["Loans"]
)

api_router.include_router(
    payments.router,
    prefix="/payments",
    tags=["Payments"]
)

api_router.include_router(
    collection.router,
    prefix="/collection",
    tags=["Collection"]
)

api_router.include_router(
    users.router,
    prefix="/users",
    tags=["Users"]
)

api_router.include_router(
    reports.router,
    prefix="/reports",
    tags=["Reports"]
)

api_router.include_router(
    notifications.router,
    prefix="/notifications",
    tags=["Notifications"]
)

api_router.include_router(
    documents.router,
    prefix="/documents",
    tags=["Documents"]
)

api_router.include_router(
    verifications.router,
    prefix="/verifications",
    tags=["Verifications"]
)
