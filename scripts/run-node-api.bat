@echo off
setlocal EnableExtensions
chcp 65001 >nul
title MilkShop - Node API

for %%I in ("%~dp0..") do set "ROOT=%%~fI"
set "API=%ROOT%\apps\api"

if not exist "%API%\package.json" (
  echo [LOI] Khong tim thay apps\api\package.json
  pause
  exit /b 1
)
if not exist "%API%\.env" (
  echo [LOI] Thieu apps\api\.env.
  echo Tao tu apps\api\.env.example va dien DATABASE_URL/JWT_KEY.
  pause
  exit /b 1
)
where node.exe >nul 2>&1
if errorlevel 1 (
  echo [LOI] Khong tim thay Node.js trong PATH.
  pause
  exit /b 1
)

set "BACKGROUND_WORKER_OWNER=node"
if not defined CART_SWEEPER_ENABLED set "CART_SWEEPER_ENABLED=true"
if not defined PAYMENT_SWEEPER_ENABLED set "PAYMENT_SWEEPER_ENABLED=true"
if not defined CHAT_IDLE_SWEEPER_ENABLED set "CHAT_IDLE_SWEEPER_ENABLED=false"
if not defined SHIPPING_SIMULATOR_ENABLED set "SHIPPING_SIMULATOR_ENABLED=false"
if not defined IMAGE_INDEXER_ENABLED set "IMAGE_INDEXER_ENABLED=false"

pushd "%API%"
set "NEED_INSTALL=0"
if not exist "node_modules\prisma\build\index.js" set "NEED_INSTALL=1"
if not exist "node_modules\typescript\bin\tsc" set "NEED_INSTALL=1"
if not exist "node_modules\@nestjs\core\package.json" set "NEED_INSTALL=1"
if not exist "node_modules\@nestjs\swagger\package.json" set "NEED_INSTALL=1"
if "%NEED_INSTALL%"=="1" (
  echo [SETUP] Dang cai/cap nhat Node API dependencies...
  where npm >nul 2>&1
  if errorlevel 1 goto :error
  call npm install
  if errorlevel 1 goto :error
)

echo [BUILD] Generating Prisma client...
node.exe "node_modules\prisma\build\index.js" generate
if errorlevel 1 goto :error

echo [BUILD] Compiling NestJS API...
node.exe "node_modules\typescript\bin\tsc" -p tsconfig.build.json
if errorlevel 1 goto :error

if not exist "dist\main.js" (
  echo [LOI] Khong tim thay dist\main.js sau khi build.
  cmd /c exit 1
  goto :error
)

echo [NODE] Starting NestJS API on PORT from .env ^(default 5300^), no watch...
node.exe "dist\main.js"
if errorlevel 1 goto :error
popd
endlocal
exit /b 0

:error
set "EXIT_CODE=%ERRORLEVEL%"
echo [LOI] Node API dung voi ma loi %EXIT_CODE%.
popd
pause
endlocal
exit /b %EXIT_CODE%
