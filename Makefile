.PHONY: help install install-dev test test-coverage build local deploy deploy-prod logs clean

PYTHON := python3
PIP := $(PYTHON) -m pip
SAM := sam

help:
	@echo "AWS Greeting App - Make Commands"
	@echo "=================================="
	@echo "  make install           Install dependencies"
	@echo "  make install-dev       Install dev dependencies"
	@echo "  make test             Run tests"
	@echo "  make test-coverage    Run tests with coverage report"
	@echo "  make build            Build SAM application"
	@echo "  make local            Run API locally"
	@echo "  make deploy           Deploy to AWS (dev)"
	@echo "  make deploy-prod      Deploy to AWS (prod)"
	@echo "  make logs             Tail Lambda logs"
	@echo "  make clean            Clean build artifacts"

install:
	$(PIP) install -r requirements.txt
	@echo "✓ Dependencies installed"

install-dev: install
	$(PIP) install pytest pytest-cov
	@echo "✓ Dev dependencies installed"

test:
	$(PYTHON) -m pytest tests/ -v
	@echo "✓ Tests completed"

test-coverage:
	$(PYTHON) -m pytest tests/ -v --cov=. --cov-report=html --cov-report=term-missing
	@echo "✓ Coverage report generated (see htmlcov/index.html)"

build:
	$(SAM) build
	@echo "✓ Build completed"

local: build
	$(SAM) local start-api --port 3000
	@echo "✓ Local API running at http://localhost:3000"

deploy: build
	$(SAM) deploy \
		--stack-name greeting-dev-stack \
		--parameter-overrides EnvironmentName=dev \
		--capabilities CAPABILITY_IAM \
		--region us-east-1
	@echo "✓ Deployed to AWS (dev)"

deploy-prod: build
	$(SAM) deploy \
		--stack-name greeting-prod-stack \
		--parameter-overrides EnvironmentName=prod \
		--capabilities CAPABILITY_IAM \
		--region us-east-1
	@echo "✓ Deployed to AWS (prod)"

logs:
	aws logs tail /aws/lambda/greeting-dev-function --follow

clean:
	rm -rf build/ .aws-sam/ dist/ *.egg-info/
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete
	@echo "✓ Clean completed"