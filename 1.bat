@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"
chcp 65001 > nul
title GitHub Auto Upload
color 0B

:: ===== 按需修改 =====
set REPO_URL=https://github.com/06124/xuhao5411.git
:: ====================

:: 1. 配置一次用户信息（仅本仓库）
git config user.name  "xuhao5411"  >nul 2>&1
git config user.email "xuhao5411@example.com" >nul 2>&1

:: 2. 初始化/关联远程
if not exist .git (
    echo [1/5] 初始化仓库...
    git init
    git remote add origin "%REPO_URL%"
)

:: 3. 获取远程分支列表
for /f %%B in ('git ls-remote --heads origin') do (
    set line=%%B
    set branch=!line:*refs/heads/=!
)

:: 默认尝试 main，否则 master
set BRANCH=main
echo !branch! | findstr /i "main" >nul || (
    echo !branch! | findstr /i "master" >nul && set BRANCH=master
)

:: 4. 拉取或创建本地分支并跟踪
git checkout "%BRANCH%" >nul 2>&1 || (
    git checkout -b "%BRANCH%" >nul 2>&1
)
git branch --set-upstream-to=origin/%BRANCH% >nul 2>&1 || (
    echo [2/5] 远程尚无 %BRANCH%，首次推送将创建...
)

:: 5. 拉取远程更新（首次可跳过）
git pull origin "%BRANCH%" --rebase --autostash >nul 2>&1

:: 6. 检查是否有改动
git add -A
git diff --cached --quiet
if errorlevel 1 (
    set /p MSG=请输入提交说明（留空=Auto update %date:~0,10%）: 
    if "!MSG!"=="" set "MSG=Auto update %date:~0,10%"
    git commit -m "!MSG!"
    echo [3/5] 提交完成
) else (
    echo [3/5] 无改动，跳过提交
)

:: 7. 推送
echo [4/5] 推送中...
git push -u origin "%BRANCH%"
echo [5/5] 推送完成！
pause
