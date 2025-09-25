# 🐳 Grafana POC - Docker Quick Start

## Prerequisites
- **Docker Desktop** installed and running
- **8GB RAM** minimum
- **Windows 10/11**

## 🚀 One-Click Setup
```bash
./docker-setup.bat
```

## 🔧 Management
```bash
./docker-management.bat
```

## 📊 Access Points
- **Grafana**: http://localhost:3000 (admin/admin)
- **Metrics API**: http://localhost:3001/api
- **pgAdmin**: http://localhost:5050 (admin@grafana-poc.com/admin)
- **PostgreSQL**: localhost:5433 (postgres/grafana123)

## ⚡ Quick Commands
```bash
# Start everything
docker compose up -d

# Stop everything  
docker compose down

# View logs
docker compose logs -f

# Container status
docker compose ps

# Backup database
docker compose exec postgres pg_dump -U postgres grafana_poc > backup.sql
```

## 🏗️ Architecture
```
Grafana (3000) ←→ Node.js API (3001) ←→ PostgreSQL (5432)
     ↓
pgAdmin (5050)
```

## 📚 Full Documentation
See **[Docker Deployment Guide](docs/06_docker_deployment_guide.md)** for complete instructions.

---
✅ **Docker deployment is the recommended approach for this POC**
