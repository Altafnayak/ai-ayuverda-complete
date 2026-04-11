# Health Buddy - Enhanced Startup Script for Windows
Write-Host "[WAIT] Preparing to start Health Buddy (AI Ayurveda)..." -ForegroundColor Cyan

# 1. Cleanup old processes (prevent port conflicts)
Write-Host "[CLEAN] Cleaning up old processes on ports 5001 and 3000..." -ForegroundColor Gray
try {
    $proc5001 = Get-NetTCPConnection -LocalPort 5001 -ErrorAction SilentlyContinue
    if ($proc5001) { Stop-Process -Id $proc5001.OwningProcess -Force }
    
    $proc3000 = Get-NetTCPConnection -LocalPort 3000 -ErrorAction SilentlyContinue
    if ($proc3000) { Stop-Process -Id $proc3000.OwningProcess -Force }
} catch {
    Write-Host "[INFO] Note: Could not automatically kill ports." -ForegroundColor Yellow
}

# 2. Check for Python and venv
$PYTHON_CMD = "python"
if (!(Get-Command python -ErrorAction SilentlyContinue)) {
    if (Get-Command py -ErrorAction SilentlyContinue) {
        $PYTHON_CMD = "py"
    } else {
        Write-Error "[ERROR] Python is not installed."
        exit 1
    }
}

Write-Host "[BACKEND] Starting Backend on Port 5001..." -ForegroundColor Yellow
if (Test-Path "backend\venv\Scripts\python.exe") {
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd backend; .\venv\Scripts\python.exe app.py"
} else {
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd backend; $PYTHON_CMD app.py"
}

# 3. Start Frontend
Write-Host "[FRONTEND] Starting Frontend..." -ForegroundColor Green
$env:BROWSER = "none" 
cd frontend
npm start
