# Complete Grafana POC Setup Guide

## Overview
This guide will walk you through setting up a complete Grafana POC with PostgreSQL backend and Node.js data generation.

## Prerequisites
- Windows 10/11
- Administrator privileges
- Internet connection

## Step-by-Step Setup

### Phase 1: Database Setup

#### 1. Install PostgreSQL
```bash
# Option 1: Manual installation (Recommended)
# Download from: https://www.postgresql.org/download/windows/
# Use password: grafana123 for this POC

# Option 2: Using winget (if available)
winget install PostgreSQL.PostgreSQL.17
```

#### 2. Setup Database
```bash
# Run the database setup script
./setup_database.bat
```

This will:
- Create `grafana_poc` database
- Create all required tables
- Insert sample data for testing

### Phase 2: Application Setup

#### 3. Install Node.js Dependencies
```bash
cd node-app
npm install
```

#### 4. Start the Metrics Application
```bash
cd node-app
npm start
```

The application will:
- Generate real-time metrics every 30 seconds
- Provide REST API endpoints
- Store data in PostgreSQL

**API Endpoints:**
- `GET /` - API documentation
- `GET /api/health` - Health check
- `GET /api/metrics` - Current metrics
- `GET /api/metrics/history` - Historical data
- `GET /api/logs` - Application logs
- `GET /api/users/activity` - User activity data

### Phase 3: Grafana Setup

#### 5. Install Grafana
```bash
# Run the Grafana setup script
./setup_grafana.bat
```

#### 6. Configure Data Source
1. Open http://localhost:3000
2. Login with admin/admin
3. Go to Configuration → Data Sources
4. Add PostgreSQL data source:
   - **Host**: localhost:5432
   - **Database**: grafana_poc
   - **User**: postgres
   - **Password**: grafana123
   - **SSL Mode**: disable

#### 7. Import Dashboards
1. Go to Dashboards → Import
2. Copy content from `grafana-config/dashboard-system-metrics.json`
3. Paste and import

### Phase 4: Testing and Validation

#### 8. Test Real-time Data
1. Verify data is updating every 30 seconds
2. Check different time ranges
3. Test refresh intervals

#### 9. Create Alerts
1. Go to Alerting → Alert Rules
2. Create rules for:
   - High CPU usage (>80%)
   - High memory usage (>85%)
   - High error rate (>3%)

#### 10. Test User Management
1. Go to Configuration → Users
2. Create test users with different roles
3. Test access permissions

## Verification Checklist

- [ ] PostgreSQL installed and running
- [ ] Database `grafana_poc` created with sample data
- [ ] Node.js application running on port 3000
- [ ] Grafana accessible at http://localhost:3000
- [ ] PostgreSQL data source connected
- [ ] System metrics dashboard displaying data
- [ ] Real-time data updates working
- [ ] Alerts configured and functional
- [ ] User management tested

## Troubleshooting

### PostgreSQL Issues
- **Connection failed**: Check PostgreSQL service is running
- **Authentication failed**: Verify password is `grafana123`
- **Database not found**: Run `setup_database.bat` again

### Node.js Issues
- **Port 3000 in use**: Change port in `config.js`
- **Database connection error**: Check PostgreSQL is running
- **NPM install fails**: Use `npm install --force`

### Grafana Issues
- **Can't access web interface**: Check service is running
- **Data source connection failed**: Verify PostgreSQL credentials
- **Dashboard not loading**: Check data source queries

## Performance Testing

### Load Testing
```bash
# Generate high-frequency data (every 5 seconds)
# Modify the interval in index.js from 30000 to 5000
```

### Query Performance
```sql
-- Test query performance
EXPLAIN ANALYZE SELECT * FROM system_metrics WHERE timestamp >= NOW() - INTERVAL '1 hour';
```

## Security Considerations

⚠️ **Important**: This POC uses default credentials for simplicity:
- PostgreSQL: postgres/grafana123
- Grafana: admin/admin

For production:
- Use strong passwords
- Enable SSL/TLS
- Configure proper firewall rules
- Set up user authentication
- Enable audit logging

## Next Steps

After completing the POC:
1. Document findings and recommendations
2. Plan production architecture
3. Consider scalability requirements
4. Evaluate security enhancements
5. Plan integration with existing systems
