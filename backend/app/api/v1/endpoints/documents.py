"""Documents API Endpoints"""
from fastapi import APIRouter, Depends, UploadFile, File
from sqlalchemy.ext.asyncio import AsyncSession
from uuid import UUID

from app.core.database import get_db
from app.core.security import get_current_user

router = APIRouter()

@router.post("/upload", summary="Upload Document")
async def upload_document(
    entity_type: str,
    entity_id: UUID,
    document_type: str,
    file: UploadFile = File(...),
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Upload document to S3"""
    return {"success": True, "data": {"document_id": "uuid", "url": "https://..."}}

@router.get("/{document_id}", summary="Get Document")
async def get_document(
    document_id: UUID,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """Get document details and URL"""
    return {"success": True, "data": {"url": "https://..."}}
