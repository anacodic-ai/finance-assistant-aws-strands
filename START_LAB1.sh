#!/bin/bash
# Lab 1 Startup Script - Bedrock Budget Assistant
# Account: rashan@bu.edu (717279713453)
# Location: Original finance-personal-assistant directory

echo "=========================================="
echo "Lab 1: Budget Assistant (Bedrock Version)"
echo "=========================================="
echo ""

# Navigate to finance-personal-assistant directory
FINANCE_DIR="/Users/rashandhillon/nov/pa-manual/ouput-data-s3-bucket/s3-knowledge-base/career/resources/amazon-bedrock-agentcore-samples/02-use-cases/finance-personal-assistant"

echo "1. Navigating to finance-personal-assistant directory..."
cd "$FINANCE_DIR"
echo "   ✅ Current directory: $(pwd)"
echo ""

# Load AWS credentials from .env file
if [ -f ".env" ]; then
    echo "2. Loading AWS credentials from .env..."
    export $(cat .env | grep -v '^#' | grep 'AWS_' | xargs)
    echo "   ✅ AWS credentials loaded from .env"
else
    echo "   ⚠️  No .env file found, using default AWS credentials"
fi
echo ""

# Verify AWS credentials
echo "3. Checking AWS credentials..."
aws sts get-caller-identity --region us-east-1 > /dev/null 2>&1
if [ $? -eq 0 ]; then
    echo "   ✅ AWS credentials verified"
    aws sts get-caller-identity --region us-east-1 | grep "Arn"
else
    echo "   ❌ AWS credentials not configured properly"
    exit 1
fi
echo ""

# Activate virtual environment if it exists, otherwise create it
if [ -d ".venv" ]; then
    echo "4. Activating virtual environment..."
    source .venv/bin/activate
    echo "   ✅ Virtual environment activated"
else
    echo "4. Creating virtual environment..."
    python3 -m venv .venv
    source .venv/bin/activate
    echo "   ✅ Virtual environment created and activated"
fi
echo ""

# Install/upgrade requirements
echo "5. Installing requirements (this may take a minute)..."
pip install --upgrade pip --quiet
pip install --force-reinstall -U -r requirements.txt --quiet
echo "   ✅ Requirements installed"
echo ""

# Launch Jupyter
echo "=========================================="
echo "🚀 Starting Jupyter Notebook..."
echo "=========================================="
echo ""
echo "The notebook will open in your browser."
echo "Run all cells from top to bottom."
echo "Press Ctrl+C here to stop Jupyter when done."
echo ""

jupyter notebook lab1-develop_a_personal_budget_assistant_strands_agent.ipynb
