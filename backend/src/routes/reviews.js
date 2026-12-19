const express = require('express');
const router = express.Router();
const { authenticate } = require('../middleware/authMiddleware');
const reviewController = require('../controllers/reviewController');

router.use(authenticate);

router.get('/', reviewController.listMine);

module.exports = router;