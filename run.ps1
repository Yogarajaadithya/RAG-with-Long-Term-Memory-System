# RAG with Long-Term Memory - Startup Script (Windows PowerShell)
# Run this script to start both the API server and Streamlit UI

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "RAG with Long-Term Memory System" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if virtual environment exists
if (!(Test-Path "venv\Scripts\Activate.ps1")) {
    Write-Host "ERROR: Virtual environment not found!" -ForegroundColor Red
    Write-Host "Please run setup.ps1 first" -ForegroundColor Yellow
    exit 1
}

# Activate virtual environment
Write-Host "Activating virtual environment..." -ForegroundColor Yellow
& ".\venv\Scripts\Activate.ps1"

# Check .env file
if (!(Test-Path ".env")) {
    Write-Host "WARNING: .env file not found!" -ForegroundColor Red
    Write-Host "Azure OpenAI credentials may not be configured" -ForegroundColor Yellow
    Write-Host ""
}

# Start API server in background
Write-Host "Starting FastAPI server..." -ForegroundColor Yellow
$apiJob = Start-Job -ScriptBlock {
    Set-Location $using:PWD
    & ".\venv\Scripts\Activate.ps1"
    python -m uvicorn src.api.main:app --reload --port 8000
}

# Wait for API to start
Write-Host "Waiting for API to initialize..." -ForegroundColor Gray
Start-Sleep -Seconds 8

# Check if API is running
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8000/health" -UseBasicParsing -TimeoutSec 5 -ErrorAction SilentlyContinue
    Write-Host "✓ API server is running" -ForegroundColor Green
} catch {
    Write-Host "⚠ API may still be initializing..." -ForegroundColor Yellow
}

# Start Streamlit UI in background
Write-Host "Starting Streamlit UI..." -ForegroundColor Yellow
$streamlitJob = Start-Job -ScriptBlock {
    Set-Location $using:PWD
    & ".\venv\Scripts\Activate.ps1"
    streamlit run src\ui\streamlit_app.py --server.port 8501
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "System Started Successfully!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "🌐 API Server:      http://localhost:8000" -ForegroundColor Cyan
Write-Host "📊 API Docs:        http://localhost:8000/docs" -ForegroundColor Cyan
Write-Host "💬 Web Interface:   http://localhost:8501" -ForegroundColor Cyan
Write-Host ""
Write-Host "Press Ctrl+C to stop all services" -ForegroundColor Yellow
Write-Host ""

# Monitor jobs and keep script running
try {
    while ($true) {
        # Check if jobs are still running
        if ($apiJob.State -ne "Running" -or $streamlitJob.State -ne "Running") {
            Write-Host ""
            Write-Host "WARNING: One or more services stopped unexpectedly" -ForegroundColor Red
            
            if ($apiJob.State -ne "Running") {
                Write-Host "API Server Status: $($apiJob.State)" -ForegroundColor Red
                Receive-Job -Job $apiJob
            }
            
            if ($streamlitJob.State -ne "Running") {
                Write-Host "Streamlit UI Status: $($streamlitJob.State)" -ForegroundColor Red
                Receive-Job -Job $streamlitJob
            }
            
            break
        }
        
        Start-Sleep -Seconds 2
    }
} finally {
    # Cleanup: Stop jobs on exit
    Write-Host ""
    Write-Host "Stopping services..." -ForegroundColor Yellow
    
    Stop-Job -Job $apiJob -ErrorAction SilentlyContinue
    Stop-Job -Job $streamlitJob -ErrorAction SilentlyContinue
    
    Remove-Job -Job $apiJob -Force -ErrorAction SilentlyContinue
    Remove-Job -Job $streamlitJob -Force -ErrorAction SilentlyContinue
    
    # Kill any remaining processes on those ports
    $processes = Get-NetTCPConnection -LocalPort 8000,8501 -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique
    foreach ($proc in $processes) {
        Stop-Process -Id $proc -Force -ErrorAction SilentlyContinue
    }
    
    Write-Host "✓ Services stopped" -ForegroundColor Green
}
