# MicroRealEstate Windows Batch Files

This directory contains Windows batch files to easily manage the MicroRealEstate application on Windows systems.

## Available Scripts

### 1. `start-dev.bat` - Development Environment
Starts the entire MicroRealEstate application in development mode with hot reloading and debugging capabilities.

**What it does:**
- Checks prerequisites (Docker, Node.js, Yarn)
- Creates a default `.env` file if none exists
- Installs dependencies if needed
- Starts all microservices and frontend applications
- Provides URLs for accessing the applications

**Usage:**
```cmd
start-dev.bat
```

**Access URLs:**
- Landlord App: http://localhost:8081/landlord
- Tenant App: http://localhost:8081/tenant

### 2. `start-prod.bat` - Production Environment
Starts the MicroRealEstate application in production mode with optimized builds.

**What it does:**
- Checks prerequisites
- Builds the application for production
- Starts all services in production mode
- Uses optimized Docker images

**Usage:**
```cmd
start-prod.bat
```

**Note:** Requires a properly configured `.env` file. Run `yarn mre configure` first if needed.

### 3. `mre-commands.bat` - Interactive Menu
Provides an interactive menu with all available commands for managing the application.

**Features:**
- Start development environment
- Start production environment
- Stop all services
- View service status
- Configure environment
- Build application
- View logs
- Restore database
- Dump database

**Usage:**
```cmd
mre-commands.bat
```

## Prerequisites

Before running any of these scripts, ensure you have:

1. **Docker Desktop** - Installed and running
2. **Node.js** - Version 20 or higher
3. **Yarn** - Package manager (will be installed automatically if missing)

## First Time Setup

1. **Clone the repository** and navigate to the `real-estate` directory
2. **Run the development script:**
   ```cmd
   start-dev.bat
   ```
3. **Wait for all services to start** (this may take several minutes on first run)
4. **Access the applications:**
   - Landlord: http://localhost:8081/landlord
   - Tenant: http://localhost:8081/tenant

## Configuration

### Development Mode
The `start-dev.bat` script creates a default `.env` file with demo data suitable for development. This includes:
- Demo database with sample data
- Default passwords and secrets
- Email sending disabled
- Signup enabled

### Production Mode
For production, you should:
1. Run `yarn mre configure` to set up proper configuration
2. Configure email service for password reset and tenant sign-in
3. Set secure passwords and secrets
4. Use `start-prod.bat` to start in production mode

## Troubleshooting

### Common Issues

1. **Docker not running**
   - Start Docker Desktop
   - Wait for it to fully initialize

2. **Port conflicts**
   - Default ports: 8081 (gateway), 27017 (MongoDB), 6379 (Redis)
   - Stop other services using these ports
   - Or modify the `.env` file to use different ports

3. **Insufficient resources**
   - Ensure Docker has enough memory allocated (recommended: 4GB+)
   - Close other resource-intensive applications

4. **Build failures**
   - Check Docker logs: `docker-compose logs`
   - Ensure all dependencies are installed: `yarn install`
   - Try rebuilding: `yarn build`

### Getting Help

- **View logs:** `docker-compose logs -f`
- **Check status:** `yarn mre status`
- **Stop services:** `yarn mre stop`
- **Restart:** Stop services, then run the start script again

## Service Architecture

The application consists of:

**Backend Services:**
- **API** (Port 8200) - Main business logic
- **Authenticator** (Port 8000) - Authentication and authorization
- **PDF Generator** (Port 8300) - Document generation
- **Emailer** (Port 8400) - Email services
- **Tenant API** (Port 8250) - Tenant-specific endpoints
- **Gateway** (Port 8081) - API gateway and reverse proxy

**Frontend Applications:**
- **Landlord App** - Property management interface
- **Tenant App** - Tenant portal

**Database Services:**
- **MongoDB** (Port 27017) - Main database
- **Redis** (Port 6379) - Caching and sessions

## Development Workflow

1. **Start development environment:** `start-dev.bat`
2. **Make changes** to your code
3. **View changes** in the browser (hot reloading enabled)
4. **Check logs** if needed: `docker-compose logs -f [service-name]`
5. **Stop services** when done: `yarn mre stop`

## Production Deployment

1. **Configure environment:** `yarn mre configure`
2. **Build application:** `yarn build`
3. **Start production:** `start-prod.bat`
4. **Monitor logs:** `docker-compose logs -f`
5. **Set up monitoring** and backup procedures

## Additional Commands

All these commands are available through `mre-commands.bat` or directly:

- `yarn mre dev` - Start development mode
- `yarn mre start` - Start production mode
- `yarn mre stop` - Stop all services
- `yarn mre status` - Check service status
- `yarn mre configure` - Configure environment
- `yarn mre build` - Build application
- `yarn mre restoredb` - Restore database from backup
- `yarn mre dumpdb` - Create database backup
