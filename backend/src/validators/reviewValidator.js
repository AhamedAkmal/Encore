function validateReview(body) {
  const errors = [];
  const { rating, comment } = body;

  if (rating === undefined || rating === null) {
    errors.push('Rating is required');
  } else if (typeof rating !== 'number' || !Number.isInteger(rating) || rating < 1 || rating > 5) {
    errors.push('Rating must be an integer between 1 and 5');
  }

  if (comment !== undefined && comment !== null) {
    if (typeof comment !== 'string') {
      errors.push('Comment must be a string');
    } else if (comment.length > 2000) {
      errors.push('Comment must not exceed 2000 characters');
    }
  }

  return { isValid: errors.length === 0, errors };
}

module.exports = { validateReview };