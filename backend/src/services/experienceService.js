const experienceRepository = require('../repositories/experienceRepository');

function getExperiences(userId, filters = {}, sortBy = 'created_at', sortOrder = 'desc') {
  return experienceRepository.findAllByUserId(userId, filters, sortBy, sortOrder);
}

function getExperienceById(id, userId) {
  const experience = experienceRepository.findByIdAndUserId(id, userId);
  if (!experience) {
    const error = new Error('Experience not found');
    error.statusCode = 404;
    error.code = 'EXPERIENCE_NOT_FOUND';
    throw error;
  }
  return experience;
}

function createExperience(userId, experienceData) {
  if (experienceData.categoryId) {
    const ownsCategory = experienceRepository.verifyCategoryOwnership(experienceData.categoryId, userId);
    if (!ownsCategory) {
      const error = new Error('Invalid category or category does not belong to you');
      error.statusCode = 400;
      error.code = 'INVALID_CATEGORY';
      throw error;
    }
  }

  return experienceRepository.create(userId, experienceData);
}

function updateExperience(id, userId, experienceData) {
  const existing = experienceRepository.findByIdAndUserId(id, userId);
  if (!existing) {
    const error = new Error('Experience not found');
    error.statusCode = 404;
    error.code = 'EXPERIENCE_NOT_FOUND';
    throw error;
  }

  if (experienceData.categoryId) {
    const ownsCategory = experienceRepository.verifyCategoryOwnership(experienceData.categoryId, userId);
    if (!ownsCategory) {
      const error = new Error('Invalid category or category does not belong to you');
      error.statusCode = 400;
      error.code = 'INVALID_CATEGORY';
      throw error;
    }
  }

  return experienceRepository.update(id, userId, experienceData);
}

function deleteExperience(id, userId) {
  const existing = experienceRepository.findByIdAndUserId(id, userId);
  if (!existing) {
    const error = new Error('Experience not found');
    error.statusCode = 404;
    error.code = 'EXPERIENCE_NOT_FOUND';
    throw error;
  }

  const deleted = experienceRepository.softDelete(id, userId);
  if (!deleted) {
    const error = new Error('Failed to delete experience');
    error.statusCode = 500;
    error.code = 'DELETE_FAILED';
    throw error;
  }

  return { success: true };
}

module.exports = {
  getExperiences,
  getExperienceById,
  createExperience,
  updateExperience,
  deleteExperience,
};