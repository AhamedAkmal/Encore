const { test, describe, before, after } = require('node:test');
const assert = require('node:assert');
const http = require('http');

const app = require('../src/app');

describe('Health Check Endpoint', () => {
  let server;

  before(() => {
    return new Promise((resolve) => {
      server = app.listen(0, resolve);
    });
  });

  after(() => {
    return new Promise((resolve) => {
      server.close(resolve);
    });
  });

  test('GET /api/v1/health returns 200 with healthy status', async () => {
    const port = server.address().port;
    
    const response = await fetch(`http://localhost:${port}/api/v1/health`);
    const data = await response.json();

    assert.strictEqual(response.status, 200);
    assert.strictEqual(data.success, true);
    assert.strictEqual(data.data.status, 'healthy');
    assert.strictEqual(data.data.database, 'connected');
    assert.ok(data.data.timestamp);
    assert.strictEqual(data.data.version, '1.0.0');
  });

  test('GET /api/v1/nonexistent returns 404 with consistent error format', async () => {
    const port = server.address().port;
    
    const response = await fetch(`http://localhost:${port}/api/v1/nonexistent`);
    const data = await response.json();

    assert.strictEqual(response.status, 404);
    assert.strictEqual(data.success, false);
    assert.strictEqual(data.error.code, 'NOT_FOUND');
    assert.ok(data.error.message.includes('not found'));
  });

    test('POST to nonexistent route returns 404 with JSON error format', async () => {
    const port = server.address().port;
    
    const response = await fetch(`http://localhost:${port}/api/v1/nonexistent-post`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ title: 'Test', rating: 5 }),
    });
    const data = await response.json();

    // This verifies:
    // 1. JSON body was parsed (no crash on malformed input)
    // 2. 404 handler returns consistent JSON format
    // 3. POST method is handled correctly
    assert.strictEqual(response.status, 404);
    assert.strictEqual(data.success, false);
    assert.strictEqual(data.error.code, 'NOT_FOUND');
    assert.ok(data.error.message.includes('not found'));
  });
});

describe('Environment Validation', () => {
  test('Required environment variables are loaded', () => {
    const config = require('../src/config/env');
    
    assert.ok(config.port > 0, 'PORT must be a positive number');
    assert.ok(['development', 'production', 'test'].includes(config.nodeEnv), 'NODE_ENV must be valid');
    assert.ok(config.databasePath, 'DATABASE_PATH must be defined');
  });
});

describe('Database Connection', () => {
  test('Database file exists and is accessible', () => {
    const fs = require('fs');
    const path = require('path');
    const config = require('../src/config/env');
    
    const dbPath = path.resolve(__dirname, '../', config.databasePath);
    assert.ok(fs.existsSync(dbPath), `Database file must exist at ${dbPath}`);
  });

  test('All required tables exist', () => {
    const db = require('../src/database/connection');
    
    const tables = db.prepare(`
      SELECT name FROM sqlite_master 
      WHERE type='table' AND name NOT LIKE 'sqlite_%'
    `).all().map(t => t.name);

    const required = ['users', 'categories', 'experiences', 'session_logs', 'reviews'];
    for (const table of required) {
      assert.ok(tables.includes(table), `Table '${table}' must exist`);
    }
  });

  test('Foreign keys are enforced', () => {
    const db = require('../src/database/connection');
    const fkStatus = db.pragma('foreign_keys', { simple: true });
    assert.strictEqual(fkStatus, 1, 'Foreign keys must be enabled');
  });
});