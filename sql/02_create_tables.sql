-- Connect to grafana_poc database before running this script

-- System metrics table for monitoring data
CREATE TABLE IF NOT EXISTS system_metrics (
    id SERIAL PRIMARY KEY,
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    cpu_usage DECIMAL(5,2) NOT NULL,
    memory_usage DECIMAL(5,2) NOT NULL,
    disk_usage DECIMAL(5,2) NOT NULL,
    network_in DECIMAL(10,2) NOT NULL,
    network_out DECIMAL(10,2) NOT NULL,
    active_users INTEGER NOT NULL,
    requests_per_minute INTEGER NOT NULL,
    response_time DECIMAL(8,2) NOT NULL,
    error_rate DECIMAL(5,2) NOT NULL
);

-- Application logs table
CREATE TABLE IF NOT EXISTS application_logs (
    id SERIAL PRIMARY KEY,
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    log_level VARCHAR(20) NOT NULL,
    message TEXT NOT NULL,
    source VARCHAR(100),
    user_id INTEGER,
    session_id VARCHAR(255),
    ip_address INET
);

-- User activity table
CREATE TABLE IF NOT EXISTS user_activity (
    id SERIAL PRIMARY KEY,
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    user_id INTEGER NOT NULL,
    action VARCHAR(100) NOT NULL,
    page_url VARCHAR(500),
    session_id VARCHAR(255),
    session_duration INTEGER, -- in seconds
    device_type VARCHAR(50),
    browser VARCHAR(100),
    ip_address INET
);

-- Server status table
CREATE TABLE IF NOT EXISTS server_status (
    id SERIAL PRIMARY KEY,
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    server_name VARCHAR(100) NOT NULL,
    status VARCHAR(20) NOT NULL, -- online, offline, maintenance
    uptime_seconds BIGINT,
    last_health_check TIMESTAMP WITH TIME ZONE
);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_system_metrics_timestamp ON system_metrics(timestamp);
CREATE INDEX IF NOT EXISTS idx_application_logs_timestamp ON application_logs(timestamp);
CREATE INDEX IF NOT EXISTS idx_application_logs_level ON application_logs(log_level);
CREATE INDEX IF NOT EXISTS idx_user_activity_timestamp ON user_activity(timestamp);
CREATE INDEX IF NOT EXISTS idx_user_activity_user_id ON user_activity(user_id);
CREATE INDEX IF NOT EXISTS idx_server_status_timestamp ON server_status(timestamp);

-- Add comments for documentation
COMMENT ON TABLE system_metrics IS 'Real-time system performance metrics';
COMMENT ON TABLE application_logs IS 'Application log entries for monitoring';
COMMENT ON TABLE user_activity IS 'User activity tracking for analytics';
COMMENT ON TABLE server_status IS 'Server health and status monitoring';
