// Database and application configuration
module.exports = {
  database: {
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT) || 5432,
    user: process.env.DB_USER || 'postgres',
    password: process.env.DB_PASSWORD || 'grafana123',
    database: process.env.DB_NAME || 'grafana_poc',
    connectionTimeoutMillis: 30000,
    idleTimeoutMillis: 30000,
    max: 20
  },
  app: {
    port: parseInt(process.env.PORT) || 3000,
    env: process.env.NODE_ENV || 'development',
    host: '0.0.0.0' // Listen on all interfaces for Docker
  }
};
