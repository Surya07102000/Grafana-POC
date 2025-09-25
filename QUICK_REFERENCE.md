# 🚀 Grafana POC - Quick Reference Card

## ⚡ Instant Setup
```bash
# One-command deployment
./docker-setup.bat
```

## 🔗 Access Points
| Service | URL | Credentials |
|---------|-----|-------------|
| **Grafana** | http://localhost:3000 | admin / admin |
| **Metrics API** | http://localhost:3001/api | No auth |
| **pgAdmin** | http://localhost:5050 | admin@grafana-poc.com / admin |
| **PostgreSQL** | localhost:5433 | postgres / grafana123 |

## 🛠️ Essential Commands
```bash
# Container management
docker compose ps                    # Status
docker compose up -d                # Start
docker compose down                 # Stop
docker compose logs -f grafana      # View logs

# Quick fixes
docker compose exec grafana grafana cli admin reset-admin-password admin
docker compose exec postgres psql -U postgres -d grafana_poc -f /docker-entrypoint-initdb.d/02_create_tables.sql

# Health checks
./test-deployment.bat
curl http://localhost:3001/api/health
```

## 📊 Working SQL Queries
```sql
-- Basic test
SELECT COUNT(*) FROM system_metrics;

-- Recent data
SELECT timestamp, cpu_usage, memory_usage FROM system_metrics ORDER BY timestamp DESC LIMIT 10;

-- Time series
SELECT EXTRACT(EPOCH FROM timestamp) * 1000 as time, cpu_usage FROM system_metrics ORDER BY time;
```

## 🆘 Emergency Recovery
```bash
# Reset everything
docker compose down -v
docker system prune -f
./docker-setup.bat
```

## 📁 Key Files
- `docker-compose.yml` - Container orchestration
- `docker-setup.bat` - One-click setup
- `docker-management.bat` - Interactive management
- `test-deployment.bat` - Health validation
- `docs/06_docker_deployment_guide.md` - Complete guide

---
**🏆 Status**: Production Ready | **📅 Updated**: Sept 2025
