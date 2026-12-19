// backend/src/routes/sync.js
const express = require('express');
const router = express.Router();
const { authenticate } = require('../middleware/authMiddleware');
const syncController = require('../controllers/syncController');

router.use(authenticate);

router.get('/pull', syncController.pull);

router.post('/push', syncController.push);

module.exports = router;