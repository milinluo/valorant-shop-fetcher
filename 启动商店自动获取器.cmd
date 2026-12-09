@echo off
chcp 65001 >nul
title 无畏契约商店自动获取器
cd /d "%~dp0"

REM 检查 Python 是否可用
python --version >nul 2>nul
if errorlevel 1 (
  echo.
  echo [错误] 未检测到 Python。
  echo 请先安装 Python 并勾选 "Add python.exe to PATH"，
  echo 安装完成后重新运行本脚本。
  echo.
  pause
  exit /b 1
)

REM 探测本地服务状态：
REM   0 = 新版运行中且已登录
REM   2 = 新版运行中但未登录（网页里点按钮即可扫码，不需要重启）
REM   3 = 旧版运行中（不支持网页内扫码，需要重启升级）
REM   1 = 没有运行
python -c "import json,urllib.request,sys;d=json.loads(urllib.request.urlopen('http://localhost:4175/api/status',timeout=2).read().decode('utf-8'));v=int(d.get('version') or 0);sys.exit(0 if (v>=2 and d.get('auth')) else (2 if v>=2 else 3))" 2>nul
if errorlevel 3 goto upgrade
if errorlevel 2 goto needlogin
if errorlevel 1 goto launch
echo.
echo 自动获取器已在后台运行且登录正常，无需重复启动。
timeout /t 3 >nul
exit /b 0

:needlogin
echo.
echo 自动获取器正在运行，但登录凭证缺失或已失效。
echo 请直接打开网页，点【自动获取今日商店】：
echo 网页里会弹出二维码，用手机 QQ 扫码后会自动保存凭证并继续获取，
echo 不需要删除 auth.json，也不需要重启本程序。
echo.
timeout /t 10 >nul
exit /b 0

:upgrade
echo.
echo 检测到旧版自动获取器正在运行，正在重启为【网页内扫码】版本...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-NetTCPConnection -LocalPort 4175 -State Listen -ErrorAction SilentlyContinue | ForEach-Object { Stop-Process -Id $_.OwningProcess -Force -ErrorAction SilentlyContinue }"
timeout /t 2 >nul
goto launch

:launch
python val_shop_fetcher.py
if errorlevel 1 (
  echo.
  echo [错误] 自动获取器启动失败，请将上方报错截图反馈给作者。
  echo.
)
pause
