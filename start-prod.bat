@echo off
setlocal enabledelayedexpansion

echo ========================================
echo   MicroRealEstate Production Starter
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

:: Check if Yarn is installed
yarn --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Yarn is not installed
    echo Installing Yarn globally...
    npm install -g yarn
    if errorlevel 1 (
        echo ERROR: Failed to install Yarn
        pause
        exit /b 1
    )
)

:: Check if .env file exists
if not exist ".env" (
    echo ERROR: .env file not found
    echo Please run 'yarn mre configure' first to set up your environment
    echo Or copy the start-dev.bat script for development mode
    pause
    exit /b 1
)

:: Install dependencies if node_modules doesn't exist
if not exist "node_modules" (
    echo Installing dependencies...
    yarn install
    if errorlevel 1 (
        echo ERROR: Failed to install dependencies
        pause
        exit /b 1
    )
    echo Dependencies installed successfully!
    echo.
)

:: Build the application first
echo Building the application for production...
yarn build
if errorlevel 1 (
    echo ERROR: Failed to build the application
    echo Please check the error messages above and try again
    pause
    exit /b 1
)

:: Stop any existing containers
echo Stopping any existing containers...
yarn mre stop >nul 2>&1

:: Start the production environment
echo Starting MicroRealEstate in production mode...
echo.
echo This will start all services in production mode with optimized builds.
echo.

:: Start the production environment
yarn start

:: Check if the command was successful
if errorlevel 1 (
    echo.
    echo ERROR: Failed to start the production environment
    echo Please check the error messages above and try again
    echo.
    pause
    exit /b 1
)

echo.
echo ========================================
echo   Production environment started!
echo ========================================
echo.
echo Applications are now running in production mode.
echo Check your .env file for the correct URLs.
echo.
echo To stop the services, run: yarn mre stop
echo To view logs, run: docker-compose logs -f
echo.
echo Press any key to exit...
pause >nul
