const reviewService = require('../services/reviewService');
const { validateReview } = require('../validators/reviewValidator');

function getReview(req, res, next) {
  try {
    const review = reviewService.getReview(req.params.id, req.user.userId);
    if (!review) {
      return res.status(404).json({
        success: false,
        error: { code: 'REVIEW_NOT_FOUND', message: 'No review exists for this experience' },
      });
    }
    res.status(200).json({ success: true, data: review });
  } catch (error) {
    next(error);
  }
}

function upsertReview(req, res, next) {
  try {
    const validation = validateReview(req.body);
    if (!validation.isValid) {
      return res.status(400).json({
        success: false,
        error: { code: 'VALIDATION_ERROR', message: 'Review validation failed', details: validation.errors },
      });
    }

    const { review, created } = reviewService.upsertReview(req.params.id, req.user.userId, req.body);
    res.status(created ? 201 : 200).json({ success: true, data: review });
  } catch (error) {
    next(error);
  }
}

function listMine(req, res, next) {
  try {
    const reviews = reviewService.listUserReviews(req.user.userId);
    res.status(200).json({ success: true, data: reviews });
  } catch (error) {
    next(error);
  }
}

function deleteReview(req, res, next) {
  try {
    const result = reviewService.deleteReview(req.params.id, req.user.userId);
    res.status(200).json({ success: true, data: result });
  } catch (error) {
    next(error);
  }
}

function listMine(req, res, next) {
  try {
    const reviews = reviewService.listUserReviews(req.user.userId);
    res.status(200).json({ success: true, data: reviews });
  } catch (error) {
    next(error);
  }
}

module.exports = { getReview, upsertReview, deleteReview };