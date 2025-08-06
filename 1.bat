@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"
chcp 65001 > nul
title GitHub Auto Upload
color 0B

:: ===== 按需修改 =====
set REPO_URL=https://github.com/06124/xuhao5411.git
set BRANCH=main
:: ====================

:: 1. 配置用户信息（仅本仓库）
git config user.name  "xuhao5411"  >nul 2>&1
git config user.email "xuhao5411@example.com" >nul 2>&1

:: 2. 初始化 / 远程
git remote | findstr /i "origin" >nul || git remote add origin "%REPO_URL%"

:: 3. 首次建分支
git checkout "%BRANCH%" >nul 2>&1 || git checkout -b "%BRANCH%"

:: 4. 检测改动
git add -A
git diff --cached --quiet
if errorlevel 1 (
    set "TS=%date% %time%"
    git commit -m "Auto %TS%"
) else (
    echo No changes to commit.
)

:: 5. 推送（带重试）
:retry
git push -u origin "%BRANCH%"
if errorlevel 1 (
    echo Push failed — retrying in 5s...
    timeout /t 5 >nul
    goto retry
)

echo Push succeeded!
pause
