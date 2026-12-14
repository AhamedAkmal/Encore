const app = require('./src/app');
const config = require('./src/config/env');
const db = require('./src/database/connection');

// Verify database connection before starting server
try {
  db.prepare('SELECT 1').get();
  console.log('✓ Database connection verified');
} catch (error) {
  console.error('✗ Database connection failed:', error.message);
  process.exit(1);
}

const server = app.listen(config.port, () => {
  console.log(`✓ Encore backend running on port ${config.port}`);
  console.log(`✓ Environment: ${config.nodeEnv}`);
  console.log(`✓ Health check: http://localhost:${config.port}/api/v1/health`);
});

// Graceful shutdown
process.on('SIGTERM', () => {
  console.log('SIGTERM received. Closing server...');
  server.close(() => {
    db.close();
    console.log('Server closed. Database connection released.');
    process.exit(0);
  });
});

process.on('SIGINT', () => {
  console.log('SIGINT received. Closing server...');
  server.close(() => {
    db.close();
    console.log('Server closed. Database connection released.');
    process.exit(0);
  });
});