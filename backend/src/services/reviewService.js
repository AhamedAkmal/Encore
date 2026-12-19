const reviewRepository = require('../repositories/reviewRepository');

function _assertExperienceOwnership(experienceId, userId) {
  if (!reviewRepository.verifyExperienceOwnership(experienceId, userId)) {
    const error = new Error('Experience not found');
    error.statusCode = 404;
    error.code = 'EXPERIENCE_NOT_FOUND';
    throw error;
  }
}

function getReview(experienceId, userId) {
  _assertExperienceOwnership(experienceId, userId);
  return reviewRepository.findByExperienceAndUser(experienceId, userId);
}

function listUserReviews(userId) {
  return reviewRepository.findAllByUser(userId);
}

function upsertReview(experienceId, userId, data) {
  _assertExperienceOwnership(experienceId, userId);

  const live = reviewRepository.findByExperienceAndUser(experienceId, userId);
  if (live) {
    return { review: reviewRepository.update(live.id, userId, data), created: false };
  }

  const deleted = reviewRepository.findByExperienceAndUser(experienceId, userId, true);
  if (deleted) {
    return { review: reviewRepository.update(deleted.id, userId, data, true), created: true };
  }

  return { review: reviewRepository.create(userId, experienceId, data), created: true };
}
function deleteReview(experienceId, userId) {
  _assertExperienceOwnership(experienceId, userId);

  const live = reviewRepository.findByExperienceAndUser(experienceId, userId);
  if (!live) {
    const error = new Error('Review not found');
    error.statusCode = 404;
    error.code = 'REVIEW_NOT_FOUND';
    throw error;
  }

  const deleted = reviewRepository.softDelete(live.id, userId);
  if (!deleted) {
    const error = new Error('Failed to delete review');
    error.statusCode = 500;
    error.code = 'DELETE_FAILED';
    throw error;
  }

  return { success: true };
}

module.exports = {
  listUserReviews, 
  getReview, upsertReview, deleteReview 
};