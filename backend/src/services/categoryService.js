const categoryRepository = require('../repositories/categoryRepository');

function getCategories(userId) {
  return categoryRepository.findAllByUserId(userId);
}

function getCategoryById(id, userId) {
  const category = categoryRepository.findByIdAndUserId(id, userId);
  if (!category) {
    const error = new Error('Category not found');
    error.statusCode = 404;
    error.code = 'CATEGORY_NOT_FOUND';
    throw error;
  }
  return category;
}


function createCategory(userId, categoryData) {
  if (categoryRepository.nameExistsForUser(categoryData.name, userId)) {
    const error = new Error('A category with this name already exists');
    error.statusCode = 409;
    error.code = 'DUPLICATE_CATEGORY';
    throw error;
  }
  
  return categoryRepository.create(userId, categoryData);
}

function updateCategory(id, userId, categoryData) {

  const existing = categoryRepository.findByIdAndUserId(id, userId);
  if (!existing) {
    const error = new Error('Category not found');
    error.statusCode = 404;
    error.code = 'CATEGORY_NOT_FOUND';
    throw error;
  }
  
  if (categoryRepository.nameExistsForUser(categoryData.name, userId, id)) {
    const error = new Error('A category with this name already exists');
    error.statusCode = 409;
    error.code = 'DUPLICATE_CATEGORY';
    throw error;
  }
  
  return categoryRepository.update(id, userId, categoryData);
}

function deleteCategory(id, userId) {
  const existing = categoryRepository.findByIdAndUserId(id, userId);
  if (!existing) {
    const error = new Error('Category not found');
    error.statusCode = 404;
    error.code = 'CATEGORY_NOT_FOUND';
    throw error;
  }
  
  const deleted = categoryRepository.softDelete(id, userId);
  if (!deleted) {
    const error = new Error('Failed to delete category');
    error.statusCode = 500;
    error.code = 'DELETE_FAILED';
    throw error;
  }
  
  return { success: true };
}

module.exports = {
  getCategories,
  getCategoryById,
  createCategory,
  updateCategory,
  deleteCategory,
};