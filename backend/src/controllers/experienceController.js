const experienceService = require('../services/experienceService');
const { validateExperience, validateQueryParams } = require('../validators/experienceValidator');

function getExperiences(req, res, next) {
  try {
    const queryValidation = validateQueryParams(req.query);
    if (!queryValidation.isValid) {
      return res.status(400).json({
        success: false,
        error: { code: 'VALIDATION_ERROR', message: 'Invalid query parameters', details: queryValidation.errors },
      });
    }

    const { search, categoryId, status, favourite, sortBy, sortOrder } = req.query;
    const filters = { search, categoryId, status, favourite };

    const experiences = experienceService.getExperiences(req.user.userId, filters, sortBy, sortOrder);

    res.status(200).json({ success: true, data: experiences });
  } catch (error) {
    next(error);
  }
}

function getExperienceById(req, res, next) {
  try {
    const experience = experienceService.getExperienceById(req.params.id, req.user.userId);
    res.status(200).json({ success: true, data: experience });
  } catch (error) {
    next(error);
  }
}

function createExperience(req, res, next) {
  try {
    const validation = validateExperience(req.body);
    if (!validation.isValid) {
      return res.status(400).json({
        success: false,
        error: { code: 'VALIDATION_ERROR', message: 'Experience validation failed', details: validation.errors },
      });
    }

    const experience = experienceService.createExperience(req.user.userId, req.body);
    res.status(201).json({ success: true, data: experience });
  } catch (error) {
    next(error);
  }
}

function updateExperience(req, res, next) {
  try {
    const validation = validateExperience(req.body);
    if (!validation.isValid) {
      return res.status(400).json({
        success: false,
        error: { code: 'VALIDATION_ERROR', message: 'Experience validation failed', details: validation.errors },
      });
    }

    const experience = experienceService.updateExperience(req.params.id, req.user.userId, req.body);
    res.status(200).json({ success: true, data: experience });
  } catch (error) {
    next(error);
  }
}

function deleteExperience(req, res, next) {
  try {
    const result = experienceService.deleteExperience(req.params.id, req.user.userId);
    res.status(200).json({ success: true, data: result });
  } catch (error) {
    next(error);
  }
}

module.exports = {
  getExperiences,
  getExperienceById,
  createExperience,
  updateExperience,
  deleteExperience,
};