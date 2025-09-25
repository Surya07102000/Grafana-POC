const express = require('express');
const cors = require('cors');
const { Pool } = require('pg');
const config = require('./config');

const app = express();
const port = config.app.port;

// Middleware
app.use(cors());
app.use(express.json());

// PostgreSQL connection pool
const pool = new Pool(config.database);

// Test database connection
pool.connect((err, client, release) => {
  if (err) {
    console.error('Error connecting to PostgreSQL:', err.message);
    console.log('Please ensure PostgreSQL is installed and running with the correct credentials');
  } else {
    console.log('Connected to PostgreSQL database successfully');
    release();
  }
});

// Routes
app.get('/', (req, res) => {
  res.json({
    message: 'Grafana POC Metrics API',
    version: '1.0.0',
    endpoints: {
      '/api/metrics': 'GET - Current system metrics',
      '/api/metrics/history': 'GET - Historical metrics data',
      '/api/health': 'GET - Application health status'
    }
  });
});

// Health check endpoint
app.get('/api/health', (req, res) => {
  res.json({
    status: 'healthy',
    timestamp: new Date().toISOString(),
    uptime: process.uptime(),
    memory: process.memoryUsage(),
    database: 'connected'
  });
});

// Current metrics endpoint
app.get('/api/metrics', async (req, res) => {
  try {
    // Generate mock real-time metrics
    const metrics = {
      timestamp: new Date().toISOString(),
      cpu_usage: Math.random() * 100,
      memory_usage: Math.random() * 100,
      disk_usage: Math.random() * 100,
      network_in: Math.random() * 1000,
      network_out: Math.random() * 1000,
      active_users: Math.floor(Math.random() * 500) + 50,
      requests_per_minute: Math.floor(Math.random() * 1000) + 100,
      response_time: Math.random() * 500 + 50,
      error_rate: Math.random() * 5
    };

    // Insert metrics into database
    const query = `
      INSERT INTO system_metrics 
      (timestamp, cpu_usage, memory_usage, disk_usage, network_in, network_out, 
       active_users, requests_per_minute, response_time, error_rate)
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
      RETURNING *
    `;
    
    const values = [
      metrics.timestamp,
      metrics.cpu_usage,
      metrics.memory_usage,
      metrics.disk_usage,
      metrics.network_in,
      metrics.network_out,
      metrics.active_users,
      metrics.requests_per_minute,
      metrics.response_time,
      metrics.error_rate
    ];

    await pool.query(query, values);
    res.json(metrics);
  } catch (error) {
    console.error('Error fetching metrics:', error);
    res.status(500).json({ error: 'Failed to fetch metrics' });
  }
});

// Historical metrics endpoint
app.get('/api/metrics/history', async (req, res) => {
  try {
    const limit = parseInt(req.query.limit) || 100;
    const hours = parseInt(req.query.hours) || 24;
    
    const query = `
      SELECT * FROM system_metrics 
      WHERE timestamp >= NOW() - INTERVAL '${hours} hours'
      ORDER BY timestamp DESC 
      LIMIT $1
    `;
    
    const result = await pool.query(query, [limit]);
    res.json(result.rows);
  } catch (error) {
    console.error('Error fetching historical metrics:', error);
    res.status(500).json({ error: 'Failed to fetch historical metrics' });
  }
});

// Application logs endpoint
app.get('/api/logs', async (req, res) => {
  try {
    const limit = parseInt(req.query.limit) || 50;
    const level = req.query.level || null;
    
    let query = 'SELECT * FROM application_logs';
    const params = [];
    
    if (level) {
      query += ' WHERE log_level = $1';
      params.push(level);
    }
    
    query += ' ORDER BY timestamp DESC LIMIT $' + (params.length + 1);
    params.push(limit);
    
    const result = await pool.query(query, params);
    res.json(result.rows);
  } catch (error) {
    console.error('Error fetching logs:', error);
    res.status(500).json({ error: 'Failed to fetch logs' });
  }
});

// User activity endpoint
app.get('/api/users/activity', async (req, res) => {
  try {
    const query = `
      SELECT 
        DATE(timestamp) as date,
        COUNT(*) as total_activities,
        COUNT(DISTINCT user_id) as unique_users,
        AVG(session_duration) as avg_session_duration
      FROM user_activity 
      WHERE timestamp >= NOW() - INTERVAL '30 days'
      GROUP BY DATE(timestamp)
      ORDER BY date DESC
    `;
    
    const result = await pool.query(query);
    res.json(result.rows);
  } catch (error) {
    console.error('Error fetching user activity:', error);
    res.status(500).json({ error: 'Failed to fetch user activity' });
  }
});

// Start background metrics generation
function generateBackgroundMetrics() {
  setInterval(async () => {
    try {
      const metrics = {
        timestamp: new Date().toISOString(),
        cpu_usage: Math.random() * 100,
        memory_usage: Math.random() * 100,
        disk_usage: Math.random() * 100,
        network_in: Math.random() * 1000,
        network_out: Math.random() * 1000,
        active_users: Math.floor(Math.random() * 500) + 50,
        requests_per_minute: Math.floor(Math.random() * 1000) + 100,
        response_time: Math.random() * 500 + 50,
        error_rate: Math.random() * 5
      };

      const query = `
        INSERT INTO system_metrics 
        (timestamp, cpu_usage, memory_usage, disk_usage, network_in, network_out, 
         active_users, requests_per_minute, response_time, error_rate)
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
      `;
      
      const values = Object.values(metrics);
      await pool.query(query, values);
      
      console.log(`Metrics inserted at ${metrics.timestamp}`);
    } catch (error) {
      console.error('Error inserting background metrics:', error.message);
    }
  }, 30000); // Every 30 seconds
}

// Start the server
app.listen(port, config.app.host, () => {
  console.log(`Grafana POC API running on http://${config.app.host}:${port}`);
  console.log('Generating metrics every 30 seconds...');
  console.log(`Environment: ${config.app.env}`);
  console.log(`Database host: ${config.database.host}`);
  
  // Start background metrics generation after a delay to allow DB setup
  setTimeout(generateBackgroundMetrics, 10000);
});

// Graceful shutdown
process.on('SIGINT', () => {
  console.log('Shutting down gracefully...');
  pool.end(() => {
    console.log('Database connections closed');
    process.exit(0);
  });
});
