const categoryService = require('../services/categoryService');
const { validateCategory } = require('../validators/categoryValidator');

function getCategories(req, res, next) {
  try {
    const categories = categoryService.getCategories(req.user.userId);
    res.status(200).json({
      success: true,
      data: categories,
    });
  } catch (error) {
    next(error);
  }
}

function getCategoryById(req, res, next) {
  try {
    const category = categoryService.getCategoryById(req.params.id, req.user.userId);
    res.status(200).json({
      success: true,
      data: category,
    });
  } catch (error) {
    next(error);
  }
}

function createCategory(req, res, next) {
  try {
    const validation = validateCategory(req.body);
    if (!validation.isValid) {
      return res.status(400).json({
        success: false,
        error: {
          code: 'VALIDATION_ERROR',
          message: 'Category validation failed',
          details: validation.errors,
        },
      });
    }

    const category = categoryService.createCategory(req.user.userId, req.body);
    res.status(201).json({
      success: true,
      data: category,
    });
  } catch (error) {
    next(error);
  }
}

function updateCategory(req, res, next) {
  try {
    const validation = validateCategory(req.body);
    if (!validation.isValid) {
      return res.status(400).json({
        success: false,
        error: {
          code: 'VALIDATION_ERROR',
          message: 'Category validation failed',
          details: validation.errors,
        },
      });
    }

    const category = categoryService.updateCategory(req.params.id, req.user.userId, req.body);
    res.status(200).json({
      success: true,
      data: category,
    });
  } catch (error) {
    next(error);
  }
}

function deleteCategory(req, res, next) {
  try {
    const result = categoryService.deleteCategory(req.params.id, req.user.userId);
    res.status(200).json({
      success: true,
      data: result,
    });
  } catch (error) {
    next(error);
  }
}

module.exports = {
  getCategories,
  getCategoryById,
  createCategory,
  updateCategory,
  deleteCategory,
};