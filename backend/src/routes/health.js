const express = require('express');
const router = express.Router();
const db = require('../database/connection');
const config = require('../config/env');

router.get('/', (req, res) => {
  try {
    // Verify database connectivity
    db.prepare('SELECT 1').get();
    
    res.status(200).json({
      success: true,
      data: {
        status: 'healthy',
        timestamp: new Date().toISOString(),
        environment: config.nodeEnv,
        database: 'connected',
        version: '1.0.0',
      },
    });
  } catch (error) {
    res.status(503).json({
      success: false,
      error: {
        code: 'DATABASE_UNAVAILABLE',
        message: 'Database connection failed',
      },
    });
  }
});

module.exports = router;