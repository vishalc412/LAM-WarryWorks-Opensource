.PHONY: help build up down logs test clean restart

# Colors for output
BLUE := \033[0;34m
GREEN := \033[0;32m
YELLOW := \033[0;33m
NC := \033[0m # No Color

help: ## Show this help message
	@echo "$(BLUE)WarryWorks LMS - Makefile Commands$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "$(GREEN)%-20s$(NC) %s\n", $$1, $$2}'

# Docker Commands
build: ## Build all Docker images
	@echo "$(BLUE)Building Docker images...$(NC)"
	docker-compose build

up: ## Start all services
	@echo "$(GREEN)Starting all services...$(NC)"
	docker-compose up -d
	@echo "$(GREEN)Services started!$(NC)"
	@echo "Frontend: http://localhost:3000"
	@echo "API Docs: http://localhost/api/docs"

down: ## Stop all services
	@echo "$(YELLOW)Stopping all services...$(NC)"
	docker-compose down

restart: ## Restart all services
	@make down
	@make up

logs: ## Show logs for all services
	docker-compose logs -f

logs-backend: ## Show backend logs
	docker-compose logs -f backend

logs-frontend: ## Show frontend logs
	docker-compose logs -f frontend

# Database Commands
db-init: ## Initialize database with schema
	@echo "$(BLUE)Initializing database...$(NC)"
	docker-compose exec postgres psql -U postgres -d warryworks_lms -f /docker-entrypoint-initdb.d/001_initial_schema.sql
	docker-compose exec postgres psql -U postgres -d warryworks_lms -f /docker-entrypoint-initdb.d/001_seed_data.sql
	@echo "$(GREEN)Database initialized!$(NC)"

db-shell: ## Open PostgreSQL shell
	docker-compose exec postgres psql -U postgres -d warryworks_lms

db-backup: ## Backup database
	@echo "$(BLUE)Backing up database...$(NC)"
	docker-compose exec postgres pg_dump -U postgres warryworks_lms > backup_$(shell date +%Y%m%d_%H%M%S).sql
	@echo "$(GREEN)Backup completed!$(NC)"

db-restore: ## Restore database from backup (usage: make db-restore FILE=backup.sql)
	@echo "$(YELLOW)Restoring database from $(FILE)...$(NC)"
	docker-compose exec -T postgres psql -U postgres warryworks_lms < $(FILE)
	@echo "$(GREEN)Restore completed!$(NC)"

# Testing
test: ## Run backend tests
	@echo "$(BLUE)Running tests...$(NC)"
	docker-compose exec backend pytest -v

test-coverage: ## Run tests with coverage
	@echo "$(BLUE)Running tests with coverage...$(NC)"
	docker-compose exec backend pytest --cov=app --cov-report=html --cov-report=term

# Development
backend-shell: ## Open backend container shell
	docker-compose exec backend bash

frontend-shell: ## Open frontend container shell
	docker-compose exec frontend sh

backend-install: ## Install backend dependencies
	docker-compose exec backend pip install -r requirements.txt

frontend-install: ## Install frontend dependencies
	docker-compose exec frontend npm install

# Code Quality
lint-backend: ## Lint backend code
	docker-compose exec backend black app/
	docker-compose exec backend flake8 app/
	docker-compose exec backend mypy app/

lint-frontend: ## Lint frontend code
	docker-compose exec frontend npm run lint

format-backend: ## Format backend code
	docker-compose exec backend black app/
	docker-compose exec backend isort app/

# Monitoring
status: ## Show status of all services
	docker-compose ps

stats: ## Show resource usage statistics
	docker stats

# Cleanup
clean: ## Stop and remove all containers, networks, and volumes
	@echo "$(YELLOW)Warning: This will remove all data!$(NC)"
	@read -p "Are you sure? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		docker-compose down -v; \
		echo "$(GREEN)Cleanup completed!$(NC)"; \
	fi

clean-build: ## Remove Docker build cache
	docker system prune -af

# Quick Start
quickstart: build up db-init ## Complete setup (build, start, init database)
	@echo "$(GREEN)===============================================$(NC)"
	@echo "$(GREEN)WarryWorks LMS is ready!$(NC)"
	@echo "$(GREEN)===============================================$(NC)"
	@echo ""
	@echo "Access URLs:"
	@echo "  Frontend:     http://localhost:3000"
	@echo "  API Docs:     http://localhost/api/docs"
	@echo "  API Gateway:  http://localhost/api/v1"
	@echo ""
	@echo "Default Login:"
	@echo "  Email:    admin@warryworks.com"
	@echo "  Password: Admin@123"
	@echo ""
	@echo "Useful commands:"
	@echo "  make logs        - View logs"
	@echo "  make test        - Run tests"
	@echo "  make down        - Stop services"
	@echo ""
