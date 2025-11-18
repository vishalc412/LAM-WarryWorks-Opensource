"""
WarryWorks LMS Configuration
"""

from pydantic_settings import BaseSettings
from typing import List
import os


class Settings(BaseSettings):
    """Application settings"""

    # Application
    PROJECT_NAME: str = "WarryWorks NBFC Loan Management System"
    VERSION: str = "1.0.0"
    ENVIRONMENT: str = os.getenv("ENVIRONMENT", "development")
    DEBUG: bool = os.getenv("DEBUG", "True") == "True"

    # API
    API_V1_PREFIX: str = "/api/v1"

    # Security
    SECRET_KEY: str = os.getenv("SECRET_KEY", "your-secret-key-change-in-production")
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60
    REFRESH_TOKEN_EXPIRE_DAYS: int = 7

    # Database
    DATABASE_URL: str = os.getenv(
        "DATABASE_URL",
        "postgresql+asyncpg://postgres:postgres@localhost:5432/warryworks_lms"
    )
    DATABASE_POOL_SIZE: int = 20
    DATABASE_MAX_OVERFLOW: int = 40

    # Redis
    REDIS_URL: str = os.getenv("REDIS_URL", "redis://localhost:6379/0")
    REDIS_CACHE_EXPIRE: int = 300  # 5 minutes

    # CORS
    CORS_ORIGINS: List[str] = [
        "http://localhost:3000",
        "http://localhost:3001",
        "https://lms.warryworks.com"
    ]

    # Rate Limiting
    RATE_LIMIT_PER_MINUTE: int = 100

    # File Upload
    MAX_UPLOAD_SIZE: int = 5 * 1024 * 1024  # 5MB
    ALLOWED_FILE_TYPES: List[str] = ["pdf", "jpg", "jpeg", "png"]
    UPLOAD_DIR: str = "/var/uploads"

    # AWS S3 (for document storage)
    AWS_ACCESS_KEY_ID: str = os.getenv("AWS_ACCESS_KEY_ID", "")
    AWS_SECRET_ACCESS_KEY: str = os.getenv("AWS_SECRET_ACCESS_KEY", "")
    AWS_REGION: str = os.getenv("AWS_REGION", "ap-south-1")
    S3_BUCKET_NAME: str = os.getenv("S3_BUCKET_NAME", "warryworks-lms-documents")

    # Email Configuration
    SMTP_HOST: str = os.getenv("SMTP_HOST", "smtp.gmail.com")
    SMTP_PORT: int = int(os.getenv("SMTP_PORT", "587"))
    SMTP_USER: str = os.getenv("SMTP_USER", "")
    SMTP_PASSWORD: str = os.getenv("SMTP_PASSWORD", "")
    EMAIL_FROM: str = os.getenv("EMAIL_FROM", "noreply@warryworks.com")

    # SMS Configuration (MSG91 or similar)
    SMS_API_KEY: str = os.getenv("SMS_API_KEY", "")
    SMS_SENDER_ID: str = os.getenv("SMS_SENDER_ID", "WRRYWK")
    SMS_ENABLED: bool = os.getenv("SMS_ENABLED", "False") == "True"

    # WhatsApp Configuration
    WHATSAPP_API_KEY: str = os.getenv("WHATSAPP_API_KEY", "")
    WHATSAPP_ENABLED: bool = os.getenv("WHATSAPP_ENABLED", "False") == "True"

    # Third-party Integrations
    # CIBIL
    CIBIL_API_URL: str = os.getenv("CIBIL_API_URL", "")
    CIBIL_API_KEY: str = os.getenv("CIBIL_API_KEY", "")
    CIBIL_MEMBER_ID: str = os.getenv("CIBIL_MEMBER_ID", "")

    # Aadhaar eKYC (UIDAI)
    AADHAAR_API_URL: str = os.getenv("AADHAAR_API_URL", "")
    AADHAAR_API_KEY: str = os.getenv("AADHAAR_API_KEY", "")

    # PAN Verification (NSDL)
    PAN_API_URL: str = os.getenv("PAN_API_URL", "")
    PAN_API_KEY: str = os.getenv("PAN_API_KEY", "")

    # Bank Account Verification
    BANK_VERIFY_API_URL: str = os.getenv("BANK_VERIFY_API_URL", "")
    BANK_VERIFY_API_KEY: str = os.getenv("BANK_VERIFY_API_KEY", "")

    # Payment Gateway (Razorpay)
    RAZORPAY_KEY_ID: str = os.getenv("RAZORPAY_KEY_ID", "")
    RAZORPAY_KEY_SECRET: str = os.getenv("RAZORPAY_KEY_SECRET", "")
    RAZORPAY_WEBHOOK_SECRET: str = os.getenv("RAZORPAY_WEBHOOK_SECRET", "")

    # Kafka
    KAFKA_BOOTSTRAP_SERVERS: List[str] = [
        os.getenv("KAFKA_BOOTSTRAP_SERVERS", "localhost:9092")
    ]
    KAFKA_TOPIC_PREFIX: str = "warryworks.lms"

    # Logging
    LOG_LEVEL: str = os.getenv("LOG_LEVEL", "INFO")
    LOG_FILE: str = os.getenv("LOG_FILE", "/var/log/warryworks-lms/app.log")

    # Monitoring
    SENTRY_DSN: str = os.getenv("SENTRY_DSN", "")
    PROMETHEUS_ENABLED: bool = os.getenv("PROMETHEUS_ENABLED", "True") == "True"

    class Config:
        case_sensitive = True
        env_file = ".env"


settings = Settings()
