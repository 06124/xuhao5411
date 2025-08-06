@echo off
title WeatherBoard
chcp 65001 > nul

:: 1. 切到项目根目录
cd /d "%~dp0"

:: 2. 安装依赖（只做一次）
echo 正在检查依赖...
cd backend
python -m pip install -r requirements.txt --quiet

:: 3. 启动后端
echo 正在启动后端...
start "Backend" cmd /k "python -m uvicorn app.main:app --reload --port 8000"

:: 4. 启动前端
cd ../frontend
echo 正在启动前端...
start "Frontend" cmd /k "npm install --silent && npm run dev"

echo.
echo 后端: http://localhost:8000/docs
echo 前端: http://localhost:5173
pause
