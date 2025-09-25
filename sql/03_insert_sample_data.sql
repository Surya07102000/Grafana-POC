-- Insert sample data for testing Grafana dashboards
-- Connect to grafana_poc database before running this script

-- Insert historical system metrics (last 24 hours)
INSERT INTO system_metrics (timestamp, cpu_usage, memory_usage, disk_usage, network_in, network_out, active_users, requests_per_minute, response_time, error_rate)
SELECT 
    NOW() - (random() * INTERVAL '24 hours'),
    20 + (random() * 60)::DECIMAL(5,2), -- CPU usage between 20-80%
    30 + (random() * 50)::DECIMAL(5,2), -- Memory usage between 30-80%
    40 + (random() * 40)::DECIMAL(5,2), -- Disk usage between 40-80%
    (50 + random() * 950)::DECIMAL(10,2), -- Network in: 50-1000 MB/s
    (30 + random() * 470)::DECIMAL(10,2), -- Network out: 30-500 MB/s
    (50 + random() * 450)::INTEGER, -- Active users: 50-500
    (100 + random() * 900)::INTEGER, -- Requests per minute: 100-1000
    (50 + random() * 450)::DECIMAL(8,2), -- Response time: 50-500ms
    (random() * 5)::DECIMAL(5,2) -- Error rate: 0-5%
FROM generate_series(1, 100); -- Generate 100 sample records

-- Insert sample application logs
INSERT INTO application_logs (timestamp, log_level, message, source, user_id, session_id, ip_address)
VALUES
    (NOW() - INTERVAL '1 hour', 'INFO', 'User logged in successfully', 'auth-service', 1001, 'sess_abc123', '192.168.1.100'),
    (NOW() - INTERVAL '2 hours', 'WARN', 'High memory usage detected', 'monitoring', NULL, NULL, NULL),
    (NOW() - INTERVAL '3 hours', 'ERROR', 'Database connection timeout', 'db-service', NULL, NULL, NULL),
    (NOW() - INTERVAL '4 hours', 'INFO', 'Scheduled backup completed', 'backup-service', NULL, NULL, NULL),
    (NOW() - INTERVAL '5 hours', 'DEBUG', 'Cache refresh operation', 'cache-service', NULL, NULL, NULL),
    (NOW() - INTERVAL '6 hours', 'ERROR', 'Payment processing failed', 'payment-service', 1002, 'sess_def456', '192.168.1.101'),
    (NOW() - INTERVAL '7 hours', 'INFO', 'New user registration', 'user-service', 1003, 'sess_ghi789', '192.168.1.102'),
    (NOW() - INTERVAL '8 hours', 'WARN', 'API rate limit exceeded', 'api-gateway', 1001, 'sess_jkl012', '192.168.1.100');

-- Insert more log entries with random data
INSERT INTO application_logs (timestamp, log_level, message, source, user_id, session_id, ip_address)
SELECT 
    NOW() - (random() * INTERVAL '24 hours'),
    CASE 
        WHEN random() < 0.6 THEN 'INFO'
        WHEN random() < 0.8 THEN 'WARN'
        WHEN random() < 0.95 THEN 'ERROR'
        ELSE 'DEBUG'
    END,
    CASE 
        WHEN random() < 0.3 THEN 'User authentication event'
        WHEN random() < 0.5 THEN 'Database query executed'
        WHEN random() < 0.7 THEN 'API request processed'
        WHEN random() < 0.9 THEN 'Background job completed'
        ELSE 'System health check'
    END,
    CASE 
        WHEN random() < 0.2 THEN 'auth-service'
        WHEN random() < 0.4 THEN 'api-gateway'
        WHEN random() < 0.6 THEN 'db-service'
        WHEN random() < 0.8 THEN 'user-service'
        ELSE 'monitoring'
    END,
    (1000 + random() * 100)::INTEGER,
    'sess_' || substr(md5(random()::text), 1, 8),
    ('192.168.1.' || (100 + random() * 50)::INTEGER)::INET
FROM generate_series(1, 50);

-- Insert sample user activity data
INSERT INTO user_activity (timestamp, user_id, action, page_url, session_id, session_duration, device_type, browser, ip_address)
VALUES
    (NOW() - INTERVAL '1 hour', 1001, 'login', '/auth/login', 'sess_abc123', 1800, 'desktop', 'Chrome', '192.168.1.100'),
    (NOW() - INTERVAL '2 hours', 1002, 'page_view', '/dashboard', 'sess_def456', 3600, 'mobile', 'Safari', '192.168.1.101'),
    (NOW() - INTERVAL '3 hours', 1003, 'purchase', '/checkout', 'sess_ghi789', 2400, 'desktop', 'Firefox', '192.168.1.102'),
    (NOW() - INTERVAL '4 hours', 1001, 'logout', '/auth/logout', 'sess_abc123', 1800, 'desktop', 'Chrome', '192.168.1.100'),
    (NOW() - INTERVAL '5 hours', 1004, 'registration', '/auth/register', 'sess_jkl012', 600, 'tablet', 'Edge', '192.168.1.103');

-- Insert more user activity with random data
INSERT INTO user_activity (timestamp, user_id, action, page_url, session_id, session_duration, device_type, browser, ip_address)
SELECT 
    NOW() - (random() * INTERVAL '7 days'),
    (1000 + random() * 100)::INTEGER,
    CASE 
        WHEN random() < 0.3 THEN 'page_view'
        WHEN random() < 0.5 THEN 'login'
        WHEN random() < 0.6 THEN 'logout'
        WHEN random() < 0.8 THEN 'click'
        ELSE 'purchase'
    END,
    CASE 
        WHEN random() < 0.2 THEN '/dashboard'
        WHEN random() < 0.4 THEN '/products'
        WHEN random() < 0.6 THEN '/profile'
        WHEN random() < 0.8 THEN '/settings'
        ELSE '/checkout'
    END,
    'sess_' || substr(md5(random()::text), 1, 8),
    (300 + random() * 3300)::INTEGER, -- Session duration: 5 minutes to 1 hour
    CASE 
        WHEN random() < 0.6 THEN 'desktop'
        WHEN random() < 0.8 THEN 'mobile'
        ELSE 'tablet'
    END,
    CASE 
        WHEN random() < 0.4 THEN 'Chrome'
        WHEN random() < 0.6 THEN 'Firefox'
        WHEN random() < 0.8 THEN 'Safari'
        ELSE 'Edge'
    END,
    ('192.168.1.' || (100 + random() * 50)::INTEGER)::INET
FROM generate_series(1, 200);

-- Insert sample server status data
INSERT INTO server_status (timestamp, server_name, status, uptime_seconds, last_health_check)
VALUES
    (NOW(), 'web-server-1', 'online', 864000, NOW()),
    (NOW(), 'web-server-2', 'online', 432000, NOW()),
    (NOW(), 'db-server-1', 'online', 1728000, NOW()),
    (NOW(), 'api-gateway', 'online', 345600, NOW()),
    (NOW(), 'cache-server', 'maintenance', 0, NOW() - INTERVAL '2 hours');

-- Create a view for dashboard queries
CREATE OR REPLACE VIEW metrics_summary AS
SELECT 
    DATE_TRUNC('hour', timestamp) as hour,
    AVG(cpu_usage) as avg_cpu,
    MAX(cpu_usage) as max_cpu,
    AVG(memory_usage) as avg_memory,
    MAX(memory_usage) as max_memory,
    AVG(response_time) as avg_response_time,
    SUM(requests_per_minute) as total_requests,
    AVG(error_rate) as avg_error_rate,
    COUNT(*) as sample_count
FROM system_metrics 
GROUP BY DATE_TRUNC('hour', timestamp)
ORDER BY hour DESC;
