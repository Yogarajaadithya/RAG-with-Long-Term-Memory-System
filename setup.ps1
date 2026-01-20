# Setup script for RAG with Long-Term Memory (Windows PowerShell)
# Run this script to set up the project environment

Write-Host "Setting up RAG with Long-Term Memory..." -ForegroundColor Cyan
Write-Host ""

# Check Python version
Write-Host "Checking Python version..." -ForegroundColor Yellow
$pythonVersion = python --version 2>&1
if ($pythonVersion -match "Python (\d+)\.(\d+)") {
    $major = [int]$matches[1]
    $minor = [int]$matches[2]
    
    if ($major -lt 3 -or ($major -eq 3 -and $minor -lt 9)) {
        Write-Host "ERROR: Python 3.9+ is required. Current version: $pythonVersion" -ForegroundColor Red
        exit 1
    }
    Write-Host "✓ Python version OK: $pythonVersion" -ForegroundColor Green
} else {
    Write-Host "ERROR: Python not found. Please install Python 3.9+" -ForegroundColor Red
    exit 1
}

# Create virtual environment
Write-Host ""
Write-Host "Creating virtual environment..." -ForegroundColor Yellow
if (Test-Path "venv") {
    Write-Host "Virtual environment already exists, skipping..." -ForegroundColor Gray
} else {
    python -m venv venv
    Write-Host "✓ Virtual environment created" -ForegroundColor Green
}

# Activate virtual environment
Write-Host ""
Write-Host "Activating virtual environment..." -ForegroundColor Yellow
& ".\venv\Scripts\Activate.ps1"

# Upgrade pip
Write-Host ""
Write-Host "Upgrading pip..." -ForegroundColor Yellow
python -m pip install --upgrade pip --quiet

# Install dependencies
Write-Host ""
Write-Host "Installing dependencies..." -ForegroundColor Yellow
Write-Host "(This may take a few minutes)" -ForegroundColor Gray
pip install -r requirements.txt --quiet
Write-Host "✓ Dependencies installed" -ForegroundColor Green

# Create data directories
Write-Host ""
Write-Host "Creating data directories..." -ForegroundColor Yellow
$directories = @("data\memory", "data\embeddings", "data\documents")
foreach ($dir in $directories) {
    if (!(Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Write-Host "  Created: $dir" -ForegroundColor Gray
    } else {
        Write-Host "  Exists: $dir" -ForegroundColor Gray
    }
}
Write-Host "✓ Data directories ready" -ForegroundColor Green

# Check .env file
Write-Host ""
Write-Host "Checking configuration..." -ForegroundColor Yellow
if (Test-Path ".env") {
    Write-Host "✓ .env file found" -ForegroundColor Green
} else {
    Write-Host "⚠ .env file not found!" -ForegroundColor Red
    Write-Host "  Please create .env file with your Azure OpenAI credentials" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Setup complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "To start the system, run: .\run.ps1" -ForegroundColor Yellow
Write-Host "Or manually:" -ForegroundColor Yellow
Write-Host "  1. Activate environment: .\venv\Scripts\Activate.ps1" -ForegroundColor Gray
Write-Host "  2. Start API: python -m uvicorn src.api.main:app --reload --port 8000" -ForegroundColor Gray
Write-Host "  3. Start UI: streamlit run src\ui\streamlit_app.py --server.port 8501" -ForegroundColor Gray
Write-Host ""
