#!/bin/bash

# WarryWorks LMS - Validation Script
# Validates the entire setup

set -e

echo "🔍 WarryWorks LMS - Setup Validation"
echo "====================================="
echo ""

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Track validation status
ERRORS=0

# Function to check command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to print success
print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

# Function to print error
print_error() {
    echo -e "${RED}✗${NC} $1"
    ((ERRORS++))
}

# Function to print warning
print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

echo "📋 Checking Prerequisites..."
echo "-----------------------------------"

# Check Docker
if command_exists docker; then
    DOCKER_VERSION=$(docker --version | grep -oP '\d+\.\d+\.\d+' | head -1)
    print_success "Docker installed (v$DOCKER_VERSION)"
else
    print_error "Docker is not installed"
fi

# Check Docker Compose
if command_exists docker-compose || docker compose version >/dev/null 2>&1; then
    print_success "Docker Compose installed"
else
    print_error "Docker Compose is not installed"
fi

# Check Git
if command_exists git; then
    GIT_VERSION=$(git --version | grep -oP '\d+\.\d+\.\d+')
    print_success "Git installed (v$GIT_VERSION)"
else
    print_error "Git is not installed"
fi

echo ""
echo "📁 Checking Project Structure..."
echo "-----------------------------------"

# Check required directories
REQUIRED_DIRS=(
    "backend"
    "backend/app"
    "backend/app/api"
    "backend/app/core"
    "backend/tests"
    "frontend"
    "frontend/src"
    "database/migrations"
    "database/seeds"
    "infrastructure/nginx"
    "docs"
)

for dir in "${REQUIRED_DIRS[@]}"; do
    if [ -d "$dir" ]; then
        print_success "Directory exists: $dir"
    else
        print_error "Missing directory: $dir"
    fi
done

echo ""
echo "📄 Checking Required Files..."
echo "-----------------------------------"

# Check required files
REQUIRED_FILES=(
    "docker-compose.yml"
    "README.md"
    "QUICKSTART.md"
    "Makefile"
    "backend/Dockerfile"
    "backend/requirements.txt"
    "backend/app/main.py"
    "backend/app/core/config.py"
    "backend/.env.example"
    "frontend/Dockerfile"
    "frontend/package.json"
    "database/migrations/001_initial_schema.sql"
    "infrastructure/nginx/nginx.conf"
)

for file in "${REQUIRED_FILES[@]}"; do
    if [ -f "$file" ]; then
        print_success "File exists: $file"
    else
        print_error "Missing file: $file"
    fi
done

echo ""
echo "🐳 Checking Docker Configuration..."
echo "-----------------------------------"

# Validate docker-compose.yml
if [ -f "docker-compose.yml" ]; then
    if docker-compose config >/dev/null 2>&1 || docker compose config >/dev/null 2>&1; then
        print_success "docker-compose.yml is valid"
    else
        print_error "docker-compose.yml has syntax errors"
    fi
fi

# Check Dockerfiles
if [ -f "backend/Dockerfile" ]; then
    if grep -q "FROM python" "backend/Dockerfile"; then
        print_success "Backend Dockerfile looks valid"
    else
        print_warning "Backend Dockerfile may have issues"
    fi
fi

if [ -f "frontend/Dockerfile" ]; then
    if grep -q "FROM node" "frontend/Dockerfile"; then
        print_success "Frontend Dockerfile looks valid"
    else
        print_warning "Frontend Dockerfile may have issues"
    fi
fi

echo ""
echo "🔧 Checking Configuration Files..."
echo "-----------------------------------"

# Check environment files
if [ -f "backend/.env.example" ]; then
    print_success "Backend .env.example exists"
    if [ ! -f "backend/.env" ]; then
        print_warning "backend/.env not found (copy from .env.example)"
    fi
fi

echo ""
echo "📊 Summary"
echo "====================================="

if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}✓ All validations passed!${NC}"
    echo ""
    echo "You're ready to start:"
    echo "  make quickstart  # Build and start everything"
    echo "  make help        # See all available commands"
    exit 0
else
    echo -e "${RED}✗ Found $ERRORS error(s)${NC}"
    echo ""
    echo "Please fix the errors above before proceeding."
    exit 1
fi
