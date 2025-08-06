@echo off
cd /d "%~dp0"
chcp 65001 > nul
title GitHub Auto Upload
color 0B

:: 按需修改
set REPO_URL=https://github.com/06124/xuhao5411.git

:: 1. 配置用户信息（仅本仓库）
git config user.name  "xuhao5411" 2>nul
git config user.email "xuhao5411@example.com" 2>nul

:: 2. 初始化/关联远程
if not exist .git (
    git init
    git remote add origin "%REPO_URL%"
)

:: 3. 自动识别远程默认分支
for /f "delims=" %%B in ('git symbolic-ref refs/remotes/origin/HEAD 2^>nul ^| sed "s@^.*origin/@@"') do set BRANCH=%%B
if "%BRANCH%"=="" (
    echo Remote HEAD not found. Trying 'main'...
    set BRANCH=main
)

:: 4. 拉取远程分支名列表，确认存在
git ls-remote --heads origin "%BRANCH%" >nul 2>&1
if errorlevel 1 (
    echo Branch "%BRANCH%" does not exist on remote.
    echo Trying 'master'...
    set BRANCH=master
    git ls-remote --heads origin "%BRANCH%" >nul 2>&1
    if errorlevel 1 (
        echo Neither 'main' nor 'master' found on remote.
        echo Please create the branch on GitHub first.
        pause
        exit /b
    )
)

echo Using branch: %BRANCH%

:: 5. 创建并切换到本地分支（若不存在）
git checkout "%BRANCH%" 2>nul || git checkout -b "%BRANCH%" "origin/%BRANCH%" 2>nul

:: 6. 添加、提交、拉取、推送
git add -A
git commit -m "Auto update %date:~0,10%" || (
    echo Nothing to commit.
    pause
    exit /b
)

git pull origin "%BRANCH%" --rebase --autostash || (
    echo Pull failed. Resolve conflicts manually, then run again.
    pause
    exit /b
)

git push -u origin "%BRANCH%"
echo Push complete!
pause
