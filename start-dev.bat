@echo off
setlocal enabledelayedexpansion

echo ========================================
echo   MicroRealEstate Development Starter
echo ========================================
echo.

:: Set the script directory
set SCRIPT_DIR=%~dp0
cd /d "%SCRIPT_DIR%"

:: Check if we're in the correct directory
if not exist "package.json" (
    echo ERROR: This script must be run from the real-estate project root directory
    echo Current directory: %CD%
    echo Please navigate to the real-estate folder and run this script again.
    pause
    exit /b 1
)

:: Check prerequisites
echo Checking prerequisites...
echo.

:: Check if Docker is installed and running
docker --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Docker is not installed or not in PATH
    echo Please install Docker Desktop and ensure it's running
    pause
    exit /b 1
)

:: Check if Docker is running
docker info >nul 2>&1
if errorlevel 1 (
    echo ERROR: Docker is not running
    echo Please start Docker Desktop and try again
    pause
    exit /b 1
)

:: Check if Node.js is installed
node --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Node.js is not installed or not in PATH
    echo Please install Node.js version 20 or higher
    pause
    exit /b 1
)

:: Check Node.js version
echo Node.js version: 
node --version

:: Check if Yarn is installed
echo Checking Yarn installation...
call yarn --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Yarn is not installed
    echo Installing Yarn globally...
    call npm install -g yarn
    if errorlevel 1 (
        echo ERROR: Failed to install Yarn
        pause
        exit /b 1
    )
)

echo Yarn version: 
call yarn --version
echo.
echo Prerequisites check completed successfully!
echo.

:: Check if .env file exists, if not create one
echo Checking for .env file...
if not exist ".env" (
    echo .env file not found. Creating default configuration...
    echo.
    echo This will create a basic .env file with demo data.
    echo You can modify it later or run 'yarn mre configure' to customize settings.
    echo.
    
    :: Create a basic .env file for development
    (
        echo ###############################################################################
        echo ## Development Environment Configuration
        echo ###############################################################################
        echo.
        echo ## Redis
        echo REDIS_PASSWORD=dev_redis_password_123
        echo.
        echo ## Mongo
        echo MONGO_URL=mongodb://mongo/demodb
        echo.
        echo ## CIPHER keys for development
        echo CIPHER_KEY=dev_cipher_key_12345678901234567890123456789012
        echo CIPHER_IV_KEY=dev_cipher_iv_key_12345678901234567890123456789012
        echo.
        echo ## Gateway
        echo GATEWAY_PORT=8081
        echo CORS_ENABLED=true
        echo DOMAIN_URL=http://localhost
        echo GATEWAY_URL=http://localhost:8081
        echo.
        echo ## Authenticator secrets for development
        echo AUTHENTICATOR_ACCESS_TOKEN_SECRET=dev_access_token_secret_1234567890123456789012345678901234567890123456789012345678901234
        echo AUTHENTICATOR_REFRESH_TOKEN_SECRET=dev_refresh_token_secret_1234567890123456789012345678901234567890123456789012345678901234
        echo AUTHENTICATOR_RESET_TOKEN_SECRET=dev_reset_token_secret_1234567890123456789012345678901234567890123456789012345678901234
        echo AUTHENTICATOR_APPCREDZ_TOKEN_SECRET=dev_appcredz_token_secret_1234567890123456789012345678901234567890123456789012345678901234
        echo.
        echo ## Emailer
        echo ALLOW_SENDING_EMAILS=false
        echo EMAIL_FROM="MicroRealEstate Dev <noreply@localhost>"
        echo EMAIL_REPLY_TO=noreply@localhost
        echo.
        echo ## API
        echo DEMO_MODE=true
        echo RESTORE_DB=true
        echo.
        echo ## Frontend
        echo SIGNUP=true
        echo.
        echo ## Landlord frontend
        echo LANDLORD_BASE_PATH=/landlord
        echo LANDLORD_APP_URL=http://localhost:8081/landlord
        echo.
        echo ## Tenant frontend
        echo TENANT_BASE_PATH=/tenant
        echo TENANT_APP_URL=http://localhost:8081/tenant
    ) > .env
    
    echo .env file created successfully!
    echo.
)

:: Install only CLI workspace dependencies to avoid building the whole monorepo
echo Preparing CLI dependencies...
call yarn workspaces focus @microrealestate/cli >nul 2>&1
if errorlevel 1 (
    echo WARNING: Couldn't focus CLI workspace automatically. Trying full install of CLI only...
    pushd cli
    call yarn install
    if errorlevel 1 (
        echo ERROR: Failed to install CLI dependencies
        popd
        pause
        exit /b 1
    )
    popd
)
echo CLI dependencies ready.
echo.

:: Stop any existing containers
echo Stopping any existing containers...
call yarn mre stop >nul 2>&1

:: Start the development environment
echo Starting MicroRealEstate in development mode...
echo.
echo This will start:
echo - MongoDB database
echo - Redis cache
echo - API service
echo - Authenticator service
echo - PDF Generator service
echo - Emailer service
echo - Tenant API service
echo - Gateway service
echo - Landlord frontend
echo - Tenant frontend
echo.
echo The application will be available at:
echo - Landlord app: http://localhost:8081/landlord
echo - Tenant app: http://localhost:8081/tenant
echo.

:: Start the development environment via CLI directly to reduce root script deps
set MRE_VERSION=dev
call yarn node cli\src\index.js dev

:: If dev startup failed (usually due to Docker build network/proxy issues),
:: fall back to production images which are prebuilt and don't require building
if errorlevel 1 (
    echo.
    echo Dev startup failed. Falling back to production images to get you running...
    echo This uses prebuilt images from the registry and avoids local Docker builds.
    set MRE_VERSION=latest
    call yarn node cli\src\index.js start
    if errorlevel 1 (
        echo.
        echo ERROR: Production startup also failed.
        echo Please check your Docker/network settings and try again.
        pause
        exit /b 1
    )
)

:: Check if the command was successful
if errorlevel 1 (
    echo.
    echo ERROR: Failed to start the development environment
    echo Please check the error messages above and try again
    echo.
    echo Common issues:
    echo - Docker not running
    echo - Port conflicts (8081, 27017, 6379)
    echo - Insufficient system resources
    echo.
    pause
    exit /b 1
)

echo.
echo ========================================
echo   Development environment started!
echo ========================================
echo.
echo Applications are now running:
echo - Landlord app: http://localhost:8081/landlord
echo - Tenant app: http://localhost:8081/tenant
echo.
echo To stop the services, press Ctrl+C or run: yarn mre stop
echo To view logs, run: docker-compose logs -f
echo To rebuild services, run: yarn mre build
echo.
echo Press any key to exit...
pause >nul
