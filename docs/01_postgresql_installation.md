# PostgreSQL Installation Guide

## Prerequisites
- Windows 10/11
- Administrator privileges

## Step 1: Download PostgreSQL
1. Go to [PostgreSQL Downloads](https://www.postgresql.org/download/windows/)
2. Download PostgreSQL 17 for Windows x86-64
3. Run the installer as Administrator

## Step 2: Installation Process
1. **Installation Directory**: Keep default `C:\Program Files\PostgreSQL\17`
2. **Data Directory**: Keep default `C:\Program Files\PostgreSQL\17\data`
3. **Password**: Set password as `grafana123` (for this POC)
4. **Port**: Keep default `5432`
5. **Locale**: Keep default

## Step 3: Post-Installation Setup
1. Add PostgreSQL to system PATH:
   - Open System Properties → Environment Variables
   - Add `C:\Program Files\PostgreSQL\17\bin` to PATH
   - Restart Command Prompt/PowerShell

## Step 4: Verify Installation
```bash
psql --version
```

## Step 5: Setup Database for POC
1. Open PowerShell in the project directory
2. Run the setup script:
   ```bash
   ./setup_database.bat
   ```

## Troubleshooting
- **Permission denied**: Run as Administrator
- **Command not found**: Check PATH environment variable
- **Connection failed**: Verify PostgreSQL service is running

## Default Credentials for POC
- **Host**: localhost
- **Port**: 5432
- **Database**: grafana_poc
- **Username**: postgres
- **Password**: grafana123

⚠️ **Note**: These are demo credentials. Use secure passwords in production.
