# Grafana POC - Docker Deployment Guide

## Overview
This guide provides complete instructions for deploying the Grafana POC using Docker containers. The Docker setup includes PostgreSQL, Grafana, Node.js metrics application, and pgAdmin all orchestrated with Docker Compose.

## Prerequisites

### System Requirements
- **Windows 10/11** (64-bit)
- **Docker Desktop** 4.0 or later
- **8GB RAM** minimum (16GB recommended)
- **10GB free disk space**

### Docker Installation
1. Download Docker Desktop from: https://www.docker.com/products/docker-desktop
2. Install with default settings
3. Enable WSL2 backend (if prompted)
4. Restart your computer
5. Verify installation: `docker --version`

## Quick Start

### One-Click Setup
```bash
# Run the automated setup script
./docker-setup.bat
```

This will:
- ✅ Check Docker installation
- ✅ Build and start all containers
- ✅ Wait for services to be ready
- ✅ Open Grafana in your browser

### Manual Setup
```bash
# Build and start all services
docker compose up -d --build

# Check container status
docker compose ps

# View logs
docker compose logs -f
```

## Architecture Overview

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Grafana       │    │   Node.js       │    │   PostgreSQL    │
│   Port: 3000    │◄───│   Metrics API   │◄───│   Port: 5432    │
│                 │    │   Port: 3001    │    │                 │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                                              │
         │                                              │
         ▼                                              ▼
┌─────────────────┐                            ┌─────────────────┐
│   pgAdmin       │                            │   Docker        │
│   Port: 5050    │                            │   Volumes       │
│                 │                            │   (Data Persist)│
└─────────────────┘                            └─────────────────┘
```

## Container Services

### 1. PostgreSQL Database
- **Container**: `grafana-poc-postgres`
- **Port**: 5432
- **Database**: grafana_poc
- **Credentials**: postgres/grafana123
- **Volume**: Persistent data storage
- **Health Check**: Automatic connectivity monitoring

### 2. Node.js Metrics Application
- **Container**: `grafana-poc-metrics`
- **Port**: 3001
- **API Endpoints**: 
  - `/api/health` - Health check
  - `/api/metrics` - Current metrics
  - `/api/metrics/history` - Historical data
- **Data Generation**: Every 30 seconds
- **Health Check**: HTTP endpoint monitoring

### 3. Grafana
- **Container**: `grafana-poc-grafana`
- **Port**: 3000
- **Credentials**: admin/admin
- **Features**: 
  - Pre-configured PostgreSQL data source
  - Auto-provisioned dashboards
  - Custom plugins installed
- **Volume**: Dashboard and configuration persistence

### 4. pgAdmin (Optional)
- **Container**: `grafana-poc-pgadmin`
- **Port**: 5050
- **Credentials**: admin@grafana-poc.com/admin
- **Purpose**: Database administration interface

## Access Points

| Service | URL | Credentials |
|---------|-----|-------------|
| **Grafana** | http://localhost:3000 | admin / admin |
| **Metrics API** | http://localhost:3001/api | No auth |
| **pgAdmin** | http://localhost:5050 | admin@grafana-poc.com / admin |
| **PostgreSQL** | localhost:5432 | postgres / grafana123 |

## Container Management

### Using Docker Management Script
```bash
# Interactive management interface
./docker-management.bat
```

Options available:
1. Start Stack
2. Stop Stack  
3. Restart Stack
4. Rebuild and Start
5. View Container Status
6. View Logs
7. Clean Up
8. Backup Database
9. Open Web Interfaces

### Manual Commands
```bash
# Start all services
docker compose up -d

# Stop all services
docker compose down

# View container status
docker compose ps

# View logs (all services)
docker compose logs -f

# View logs (specific service)
docker compose logs -f grafana

# Restart specific service
docker compose restart metrics-app

# Scale metrics application
docker compose up -d --scale metrics-app=2

# Rebuild containers
docker compose up -d --build
```

## Data Persistence

### Volumes
- **postgres_data**: PostgreSQL database files
- **grafana_data**: Grafana dashboards and configuration
- **pgadmin_data**: pgAdmin settings and connections

### Backup and Restore
```bash
# Create database backup
docker compose exec postgres pg_dump -U postgres grafana_poc > backup.sql

# Restore from backup
docker compose exec -T postgres psql -U postgres grafana_poc < backup.sql

# Export Grafana dashboards
docker compose exec grafana curl -u admin:admin \
  http://localhost:3000/api/dashboards/db/system-metrics > dashboard-backup.json
```

## Configuration Files

### Docker Compose (`docker-compose.yml`)
- Service definitions
- Network configuration
- Volume mappings
- Environment variables
- Health checks

### Grafana Provisioning
- **Data Source**: `grafana-provisioning/datasources/postgres.yml`
- **Dashboards**: `grafana-provisioning/dashboards/dashboard.yml`
- **Dashboard Files**: `grafana-config/dashboards/*.json`

### PostgreSQL Configuration
- **Config File**: `postgres-config/postgresql.conf`
- **Optimized Settings**: Memory, connections, logging

## Networking

### Internal Network
- **Network Name**: `grafana-network`
- **Subnet**: 172.20.0.0/16
- **Driver**: bridge

### Service Discovery
Services communicate using container names:
- `postgres` - PostgreSQL database
- `metrics-app` - Node.js application
- `grafana` - Grafana server
- `pgadmin` - Database admin interface

## Environment Variables

### PostgreSQL
```env
POSTGRES_DB=grafana_poc
POSTGRES_USER=postgres
POSTGRES_PASSWORD=grafana123
```

### Node.js Application
```env
DB_HOST=postgres
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=grafana123
DB_NAME=grafana_poc
PORT=3000
NODE_ENV=production
```

### Grafana
```env
GF_SECURITY_ADMIN_USER=admin
GF_SECURITY_ADMIN_PASSWORD=admin
GF_INSTALL_PLUGINS=grafana-clock-panel,grafana-simple-json-datasource
```

## Monitoring and Health Checks

### Container Health
```bash
# Check health status of all containers
docker compose ps

# View health check logs
docker inspect grafana-poc-grafana --format='{{json .State.Health}}'
```

### Application Monitoring
```bash
# Check metrics API health
curl http://localhost:3001/api/health

# Check Grafana API
curl http://localhost:3000/api/health

# Check database connectivity
docker compose exec postgres pg_isready -U postgres
```

## Troubleshooting

### Common Issues

#### Container Won't Start
```bash
# Check container logs
docker compose logs [service-name]

# Check Docker system status
docker system df
docker system events
```

#### Database Connection Issues
```bash
# Verify PostgreSQL is running
docker compose exec postgres pg_isready

# Check database exists
docker compose exec postgres psql -U postgres -l
```

#### Port Conflicts
```bash
# Check what's using the ports
netstat -ano | findstr :3000
netstat -ano | findstr :5432

# Modify ports in docker-compose.yml if needed
```

#### Performance Issues
```bash
# Monitor resource usage
docker stats

# Check container resource limits
docker inspect grafana-poc-grafana | grep -i memory
```

### Log Analysis
```bash
# Application logs
docker compose logs -f metrics-app

# Database logs
docker compose logs -f postgres

# Grafana logs
docker compose logs -f grafana

# All logs with timestamps
docker compose logs -f -t
```

## Security Considerations

### Production Deployment
1. **Change Default Passwords**
   ```yaml
   environment:
     GF_SECURITY_ADMIN_PASSWORD: your-secure-password
     POSTGRES_PASSWORD: your-secure-db-password
   ```

2. **Use Docker Secrets**
   ```yaml
   secrets:
     db_password:
       file: ./secrets/db_password.txt
   ```

3. **Network Security**
   ```yaml
   networks:
     grafana-network:
       driver: bridge
       internal: true  # Disable external access
   ```

4. **SSL/TLS Configuration**
   - Add SSL certificates
   - Configure HTTPS in Grafana
   - Use SSL for PostgreSQL connections

### Access Control
- Remove pgAdmin in production
- Use reverse proxy (nginx/traefik)
- Implement authentication middleware
- Enable Grafana's built-in auth providers

## Performance Optimization

### Resource Limits
```yaml
services:
  grafana:
    deploy:
      resources:
        limits:
          memory: 512M
          cpus: '0.5'
        reservations:
          memory: 256M
          cpus: '0.25'
```

### Database Tuning
- Adjust PostgreSQL configuration
- Monitor query performance
- Add database indexes
- Configure connection pooling

### Scaling
```bash
# Scale metrics application
docker compose up -d --scale metrics-app=3

# Load balance with nginx
# Add nginx service to docker-compose.yml
```

## Maintenance

### Regular Tasks
1. **Database Maintenance**
   ```bash
   # Vacuum and analyze
   docker compose exec postgres psql -U postgres -c "VACUUM ANALYZE;"
   ```

2. **Log Rotation**
   ```bash
   # Clear old logs
   docker system prune -f
   ```

3. **Update Images**
   ```bash
   # Pull latest images
   docker compose pull
   docker compose up -d
   ```

### Monitoring Setup
- Set up container monitoring
- Configure log aggregation
- Monitor disk usage
- Alert on container failures

## Migration from Local Installation

### Data Export
```bash
# Export from local PostgreSQL
pg_dump -U postgres grafana_poc > local_backup.sql

# Import to Docker PostgreSQL
docker compose exec -T postgres psql -U postgres grafana_poc < local_backup.sql
```

### Configuration Migration
1. Export Grafana dashboards
2. Copy to `grafana-config/dashboards/`
3. Restart Grafana container
4. Verify dashboard imports

## Conclusion

The Docker deployment provides:
- ✅ **Easy Setup**: One-command deployment
- ✅ **Isolation**: Containerized services
- ✅ **Scalability**: Easy horizontal scaling
- ✅ **Portability**: Runs anywhere Docker runs
- ✅ **Consistency**: Same environment everywhere
- ✅ **Maintainability**: Simple updates and rollbacks

This setup is production-ready with proper security configurations and can be easily deployed to cloud platforms like AWS, Azure, or Google Cloud.
