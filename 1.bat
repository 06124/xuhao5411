@echo off
:: === 强制切到脚本所在目录，避免 System32 ===
cd /d "%~dp0"

:: === 设置 UTF-8 输出，防止中文乱码 ===
chcp 65001 > nul

title GitHub 一键上传脚本
color 0B

:: ========= 按需修改 =========
set REMOTE_URL=https://github.com/06124/xuhao5411.git
set BRANCH=main
:: =============================

echo.
echo ===== GitHub 一键上传脚本 =====
echo 远程仓库: %REMOTE_URL%
echo 目标分支: %BRANCH%
echo ================================
echo.

:: 1) 配置一次作者信息（只在本仓库生效）
git config user.name  "xuhao5411"
git config user.email "xuhao5411@example.com"

:: 2) 初始化/关联远程
if not exist .git (
    echo [1/5] 初始化仓库...
    git init
    git remote add origin %REMOTE_URL%
    git branch -M %BRANCH%
) else (
    echo [1/5] 已存在 Git 仓库，跳过初始化。
)

:: 3) 暂存所有改动
echo [2/5] 暂存所有改动...
git add -A

:: 4) 提交
set /p COMMIT_MSG=请输入提交说明（留空=默认）: 
if "%COMMIT_MSG%"=="" set "COMMIT_MSG=一键更新 %date:~0,10%"
git commit -m "%COMMIT_MSG%" || (
    echo 没有可提交的内容，即将退出。
    pause
    exit /b
)

:: 5) 拉取并合并
echo [3/5] 拉取远程更新...
git pull origin %BRANCH% --rebase --autostash
if errorlevel 1 (
    echo.
    echo [冲突] 合并冲突，请手动解决后再次运行。
    pause
    exit /b
)

:: 6) 推送
echo [4/5] 推送中...
git push origin %BRANCH%
if errorlevel 1 (
    echo.
    echo [失败] 推送失败，检查网络/权限。
    pause
    exit /b
)

echo.
echo [5/5] 推送完成！
pause
