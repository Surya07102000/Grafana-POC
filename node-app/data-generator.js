// Enhanced data generator for testing different scenarios
const { Pool } = require('pg');
const config = require('./config');

class DataGenerator {
  constructor() {
    this.pool = new Pool(config.database);
    this.scenarios = {
      normal: this.generateNormalMetrics.bind(this),
      highLoad: this.generateHighLoadMetrics.bind(this),
      errorSpike: this.generateErrorSpikeMetrics.bind(this),
      lowActivity: this.generateLowActivityMetrics.bind(this)
    };
    this.currentScenario = 'normal';
  }

  generateNormalMetrics() {
    return {
      cpu_usage: 20 + Math.random() * 40,      // 20-60%
      memory_usage: 30 + Math.random() * 30,   // 30-60%
      disk_usage: 40 + Math.random() * 20,     // 40-60%
      network_in: 100 + Math.random() * 400,   // 100-500 MB/s
      network_out: 50 + Math.random() * 200,   // 50-250 MB/s
      active_users: 100 + Math.floor(Math.random() * 200), // 100-300
      requests_per_minute: 200 + Math.floor(Math.random() * 300), // 200-500
      response_time: 80 + Math.random() * 120, // 80-200ms
      error_rate: Math.random() * 1.5          // 0-1.5%
    };
  }

  generateHighLoadMetrics() {
    return {
      cpu_usage: 70 + Math.random() * 25,      // 70-95%
      memory_usage: 75 + Math.random() * 20,   // 75-95%
      disk_usage: 60 + Math.random() * 30,     // 60-90%
      network_in: 500 + Math.random() * 500,   // 500-1000 MB/s
      network_out: 300 + Math.random() * 400,  // 300-700 MB/s
      active_users: 400 + Math.floor(Math.random() * 300), // 400-700
      requests_per_minute: 800 + Math.floor(Math.random() * 500), // 800-1300
      response_time: 200 + Math.random() * 400, // 200-600ms
      error_rate: 2 + Math.random() * 3         // 2-5%
    };
  }

  generateErrorSpikeMetrics() {
    const base = this.generateNormalMetrics();
    return {
      ...base,
      error_rate: 5 + Math.random() * 10,      // 5-15%
      response_time: base.response_time * 2,    // Double response time
      requests_per_minute: base.requests_per_minute * 0.7 // Reduced requests
    };
  }

  generateLowActivityMetrics() {
    return {
      cpu_usage: 5 + Math.random() * 15,       // 5-20%
      memory_usage: 20 + Math.random() * 20,   // 20-40%
      disk_usage: 30 + Math.random() * 20,     // 30-50%
      network_in: 10 + Math.random() * 50,     // 10-60 MB/s
      network_out: 5 + Math.random() * 25,     // 5-30 MB/s
      active_users: 5 + Math.floor(Math.random() * 20), // 5-25
      requests_per_minute: 20 + Math.floor(Math.random() * 50), // 20-70
      response_time: 50 + Math.random() * 50,  // 50-100ms
      error_rate: Math.random() * 0.5          // 0-0.5%
    };
  }

  async generateMetrics() {
    const metrics = this.scenarios[this.currentScenario]();
    metrics.timestamp = new Date().toISOString();
    
    const query = `
      INSERT INTO system_metrics 
      (timestamp, cpu_usage, memory_usage, disk_usage, network_in, network_out, 
       active_users, requests_per_minute, response_time, error_rate)
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
    `;
    
    const values = Object.values(metrics);
    
    try {
      await this.pool.query(query, values);
      console.log(`[${this.currentScenario.toUpperCase()}] Metrics generated at ${metrics.timestamp}`);
      return metrics;
    } catch (error) {
      console.error('Error inserting metrics:', error.message);
      throw error;
    }
  }

  async generateLogEntry(level = null, source = null) {
    const levels = ['INFO', 'WARN', 'ERROR', 'DEBUG'];
    const sources = ['auth-service', 'api-gateway', 'db-service', 'user-service', 'monitoring'];
    const messages = {
      'INFO': [
        'User authentication successful',
        'Background task completed',
        'Cache refreshed successfully',
        'Health check passed',
        'API request processed'
      ],
      'WARN': [
        'High memory usage detected',
        'API rate limit approaching',
        'Connection pool near capacity',
        'Slow query detected',
        'Unusual traffic pattern'
      ],
      'ERROR': [
        'Database connection failed',
        'Authentication timeout',
        'Payment processing error',
        'Service unavailable',
        'Critical system failure'
      ],
      'DEBUG': [
        'Cache miss recorded',
        'Database query executed',
        'Request routing information',
        'Memory allocation details',
        'Performance metrics collected'
      ]
    };

    const logLevel = level || levels[Math.floor(Math.random() * levels.length)];
    const logSource = source || sources[Math.floor(Math.random() * sources.length)];
    const messageList = messages[logLevel];
    const message = messageList[Math.floor(Math.random() * messageList.length)];

    const query = `
      INSERT INTO application_logs (timestamp, log_level, message, source, user_id, session_id, ip_address)
      VALUES ($1, $2, $3, $4, $5, $6, $7)
    `;

    const values = [
      new Date().toISOString(),
      logLevel,
      message,
      logSource,
      Math.random() > 0.5 ? Math.floor(1000 + Math.random() * 100) : null,
      'sess_' + Math.random().toString(36).substr(2, 8),
      `192.168.1.${100 + Math.floor(Math.random() * 50)}`
    ];

    try {
      await this.pool.query(query, values);
      console.log(`[LOG] ${logLevel} from ${logSource}: ${message}`);
    } catch (error) {
      console.error('Error inserting log entry:', error.message);
    }
  }

  async generateUserActivity() {
    const actions = ['login', 'logout', 'page_view', 'click', 'purchase', 'download'];
    const pages = ['/dashboard', '/products', '/profile', '/settings', '/checkout', '/help'];
    const devices = ['desktop', 'mobile', 'tablet'];
    const browsers = ['Chrome', 'Firefox', 'Safari', 'Edge'];

    const activity = {
      timestamp: new Date().toISOString(),
      user_id: 1000 + Math.floor(Math.random() * 100),
      action: actions[Math.floor(Math.random() * actions.length)],
      page_url: pages[Math.floor(Math.random() * pages.length)],
      session_id: 'sess_' + Math.random().toString(36).substr(2, 8),
      session_duration: Math.floor(300 + Math.random() * 3300), // 5 min to 1 hour
      device_type: devices[Math.floor(Math.random() * devices.length)],
      browser: browsers[Math.floor(Math.random() * browsers.length)],
      ip_address: `192.168.1.${100 + Math.floor(Math.random() * 50)}`
    };

    const query = `
      INSERT INTO user_activity 
      (timestamp, user_id, action, page_url, session_id, session_duration, device_type, browser, ip_address)
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
    `;

    try {
      await this.pool.query(query, Object.values(activity));
      console.log(`[ACTIVITY] User ${activity.user_id} performed ${activity.action} on ${activity.page_url}`);
    } catch (error) {
      console.error('Error inserting user activity:', error.message);
    }
  }

  setScenario(scenario) {
    if (this.scenarios[scenario]) {
      this.currentScenario = scenario;
      console.log(`Switched to scenario: ${scenario}`);
    } else {
      console.error(`Unknown scenario: ${scenario}. Available: ${Object.keys(this.scenarios).join(', ')}`);
    }
  }

  startDataGeneration(interval = 30000) {
    console.log(`Starting data generation with ${interval}ms interval`);
    console.log(`Current scenario: ${this.currentScenario}`);
    
    // Generate initial data
    this.generateMetrics();
    this.generateLogEntry();
    this.generateUserActivity();
    
    // Set up intervals
    setInterval(() => this.generateMetrics(), interval);
    setInterval(() => this.generateLogEntry(), interval / 2); // More frequent logs
    setInterval(() => this.generateUserActivity(), interval / 3); // Even more frequent user activity
    
    // Randomly switch scenarios for testing
    setInterval(() => {
      const scenarios = Object.keys(this.scenarios);
      const randomScenario = scenarios[Math.floor(Math.random() * scenarios.length)];
      this.setScenario(randomScenario);
    }, 300000); // Switch scenario every 5 minutes
  }

  async cleanup() {
    await this.pool.end();
    console.log('Data generator cleanup completed');
  }
}

module.exports = DataGenerator;

// If run directly
if (require.main === module) {
  const generator = new DataGenerator();
  
  // Handle graceful shutdown
  process.on('SIGINT', async () => {
    console.log('\nShutting down data generator...');
    await generator.cleanup();
    process.exit(0);
  });
  
  // Start generation
  generator.startDataGeneration(10000); // Generate every 10 seconds for testing
}
