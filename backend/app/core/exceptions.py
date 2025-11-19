"""
Custom Exceptions for WarryWorks LMS
"""

from typing import Any, Dict, List, Optional
from fastapi import status


class LMSException(Exception):
    """Base exception for LMS"""

    def __init__(
        self,
        message: str,
        error_code: str,
        status_code: int = status.HTTP_400_BAD_REQUEST,
        details: Optional[List[Dict[str, Any]]] = None
    ):
        self.message = message
        self.error_code = error_code
        self.status_code = status_code
        self.details = details or []
        super().__init__(self.message)


class AuthenticationException(LMSException):
    """Authentication related exceptions"""

    def __init__(self, message: str = "Authentication failed", details: Optional[List] = None):
        super().__init__(
            message=message,
            error_code="AUTHENTICATION_ERROR",
            status_code=status.HTTP_401_UNAUTHORIZED,
            details=details
        )


class AuthorizationException(LMSException):
    """Authorization related exceptions"""

    def __init__(self, message: str = "Insufficient permissions", details: Optional[List] = None):
        super().__init__(
            message=message,
            error_code="AUTHORIZATION_ERROR",
            status_code=status.HTTP_403_FORBIDDEN,
            details=details
        )


class NotFoundException(LMSException):
    """Resource not found exceptions"""

    def __init__(self, resource: str, identifier: Any):
        super().__init__(
            message=f"{resource} not found",
            error_code="NOT_FOUND",
            status_code=status.HTTP_404_NOT_FOUND,
            details=[{"resource": resource, "identifier": str(identifier)}]
        )


class ValidationException(LMSException):
    """Validation exceptions"""

    def __init__(self, message: str, details: Optional[List] = None):
        super().__init__(
            message=message,
            error_code="VALIDATION_ERROR",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            details=details
        )


class DuplicateException(LMSException):
    """Duplicate resource exceptions"""

    def __init__(self, resource: str, field: str, value: Any):
        super().__init__(
            message=f"{resource} already exists",
            error_code="DUPLICATE_ERROR",
            status_code=status.HTTP_409_CONFLICT,
            details=[{"resource": resource, "field": field, "value": str(value)}]
        )


class BusinessRuleException(LMSException):
    """Business rule violation exceptions"""

    def __init__(self, message: str, rule: str, details: Optional[List] = None):
        super().__init__(
            message=message,
            error_code="BUSINESS_RULE_VIOLATION",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            details=details or [{"rule": rule}]
        )


class ExternalServiceException(LMSException):
    """External service integration exceptions"""

    def __init__(self, service: str, message: str, details: Optional[List] = None):
        super().__init__(
            message=f"{service} integration failed: {message}",
            error_code="EXTERNAL_SERVICE_ERROR",
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            details=details or [{"service": service}]
        )
