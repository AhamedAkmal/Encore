function validateSession(body, requireExperience = true) {
  const errors = [];
  const { experienceId, sessionDate, durationMinutes, moodRating, notes } = body;

  if (requireExperience) {
    if (!experienceId || typeof experienceId !== 'string' || experienceId.trim().length === 0) {
      errors.push('Experience is required');
    }
  }

  if (!sessionDate || typeof sessionDate !== 'string') {
    errors.push('Session date is required');
  } else {
    const parsed = new Date(sessionDate);
    if (isNaN(parsed.getTime())) {
      errors.push('Session date must be a valid date');
    }
  }

  if (durationMinutes !== undefined && durationMinutes !== null) {
    if (typeof durationMinutes !== 'number' || !Number.isInteger(durationMinutes) || durationMinutes <= 0) {
      errors.push('Duration must be a positive integer (minutes)');
    }
  }

  if (moodRating !== undefined && moodRating !== null) {
    if (typeof moodRating !== 'number' || !Number.isInteger(moodRating) || moodRating < 1 || moodRating > 5) {
      errors.push('Mood rating must be an integer between 1 and 5');
    }
  }

  if (notes !== undefined && notes !== null) {
    if (typeof notes !== 'string') {
      errors.push('Notes must be a string');
    } else if (notes.length > 1000) {
      errors.push('Notes must not exceed 1000 characters');
    }
  }

  return { isValid: errors.length === 0, errors };
}

module.exports = { validateSession };