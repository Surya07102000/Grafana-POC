# Grafana Installation Guide

## Method 1: Windows Installer (Recommended)

### Step 1: Download Grafana
1. Go to [Grafana Downloads](https://grafana.com/grafana/download)
2. Select "Windows" platform
3. Download the Windows installer (.msi file)

### Step 2: Install Grafana
1. Run the installer as Administrator
2. Follow the installation wizard with default settings
3. Grafana will be installed as a Windows service

### Step 3: Start Grafana Service
```powershell
# Start Grafana service
net start grafana

# Or use Services.msc to start "Grafana" service
```

### Step 4: Access Grafana Web Interface
1. Open browser and go to: `http://localhost:3000`
2. **Default credentials**:
   - Username: `admin`
   - Password: `admin`
3. You'll be prompted to change the password on first login

## Method 2: Portable/Standalone Version

### Step 1: Download Portable Version
1. Download the Windows binary from Grafana website
2. Extract to desired folder (e.g., `C:\grafana`)

### Step 2: Run Grafana
```powershell
cd C:\grafana\bin
./grafana-server.exe
```

### Step 3: Access Web Interface
- Open browser: `http://localhost:3000`
- Login with admin/admin

## Method 3: Using Chocolatey

```powershell
# Install Chocolatey first if not installed
Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

# Install Grafana
choco install grafana

# Start service
net start grafana
```

## Configuration Files
- **Config file**: `C:\Program Files\GrafanaLabs\grafana\conf\defaults.ini`
- **Data directory**: `C:\Program Files\GrafanaLabs\grafana\data`
- **Logs**: `C:\Program Files\GrafanaLabs\grafana\data\log`

## Default Settings
- **Port**: 3000
- **Admin user**: admin
- **Admin password**: admin (change on first login)

## Next Steps
After installation:
1. Configure PostgreSQL data source
2. Import sample dashboards
3. Set up alerts and notifications
4. Configure user access controls

## Troubleshooting
- **Port 3000 in use**: Check if another service is using the port
- **Service won't start**: Check Windows Event Logs
- **Permission issues**: Run as Administrator
