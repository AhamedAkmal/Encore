const express = require('express');
const router = express.Router();
const { authenticate } = require('../middleware/authMiddleware');
const reviewService = require('../services/reviewService');

router.use(authenticate);

router.get('/', (req, res, next) => {
  try {
    const reviews = reviewService.listUserReviews(req.user.userId);
    res.status(200).json({ success: true, data: reviews });
  } catch (error) {
    next(error);
  }
});

module.exports = router;