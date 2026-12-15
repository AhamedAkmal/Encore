const express = require('express');
const cors = require('cors');
const config = require('./config/env');

const app = express();

// Middleware
app.use(cors());
app.use(express.json({ limit: '1mb' }));
app.use(express.urlencoded({ extended: true }));

// Request logging (simple)
app.use((req, res, next) => {
  console.log(`${new Date().toISOString()} ${req.method} ${req.path}`);
  next();
});

// API Routes
app.use('/api/v1/health', require('./routes/health'));
app.use('/api/v1/auth', require('./routes/auth'));

// Reserved route groups for future modules (not implemented yet)
// app.use('/api/v1/auth', require('./routes/auth'));
// app.use('/api/v1/categories', require('./routes/categories'));
// app.use('/api/v1/experiences', require('./routes/experiences'));
// app.use('/api/v1/sessions', require('./routes/sessions'));
// app.use('/api/v1/reviews', require('./routes/reviews'));
// app.use('/api/v1/sync', require('./routes/sync'));


// 404 Handler
app.use((req, res) => {
  res.status(404).json({
    success: false,
    error: {
      code: 'NOT_FOUND',
      message: `Route ${req.method} ${req.originalUrl} not found`,
    },
  });
});

// Centralized Error Handler
app.use((err, req, res, next) => {
  console.error('Unhandled error:', err);
  
  const statusCode = err.statusCode || 500;
  const message = config.nodeEnv === 'production' 
    ? 'Internal server error' 
    : err.message;

  res.status(statusCode).json({
    success: false,
    error: {
      code: err.code || 'INTERNAL_ERROR',
      message,
    },
  });
});

module.exports = app;