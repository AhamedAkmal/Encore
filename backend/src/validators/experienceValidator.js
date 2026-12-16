const VALID_STATUSES = ['planned', 'in_progress', 'completed', 'dropped'];
const VALID_SORT_FIELDS = ['created_at', 'updated_at', 'title', 'planned_date', 'status'];
const VALID_SORT_ORDERS = ['asc', 'desc'];

function validateExperience(body) {
  const errors = [];
  const { title, description, categoryId, status, plannedDate, isFavourite } = body;

  // Title validation (required)
  if (!title || typeof title !== 'string') {
    errors.push('Title is required');
  } else {
    const trimmedTitle = title.trim();
    if (trimmedTitle.length === 0) {
      errors.push('Title cannot be empty');
    } else if (trimmedTitle.length > 200) {
      errors.push('Title must not exceed 200 characters');
    }
  }

  // Description validation (optional)
  if (description !== undefined && description !== null) {
    if (typeof description !== 'string') {
      errors.push('Description must be a string');
    } else if (description.length > 2000) {
      errors.push('Description must not exceed 2000 characters');
    }
  }

  // Status validation
  if (status !== undefined && status !== null) {
    if (!VALID_STATUSES.includes(status)) {
      errors.push(`Status must be one of: ${VALID_STATUSES.join(', ')}`);
    }
  }

  // Planned date validation (optional)
  if (plannedDate !== undefined && plannedDate !== null) {
    const dateObj = new Date(plannedDate);
    if (isNaN(dateObj.getTime())) {
      errors.push('Planned date must be a valid date format');
    }
  }

  // Favourite validation
  if (isFavourite !== undefined && isFavourite !== null) {
    if (typeof isFavourite !== 'boolean' && isFavourite !== 0 && isFavourite !== 1) {
      errors.push('isFavourite must be a boolean');
    }
  }

  return { isValid: errors.length === 0, errors };
}

function validateQueryParams(query) {
  const errors = [];
  const { search, categoryId, status, favourite, sortBy, sortOrder } = query;

  // Status filter validation
  if (status && !VALID_STATUSES.includes(status)) {
    errors.push(`Invalid status filter. Must be one of: ${VALID_STATUSES.join(', ')}`);
  }

  // Favourite filter validation
  if (favourite && !['true', 'false', '1', '0'].includes(favourite)) {
    errors.push('Favourite filter must be true/false or 1/0');
  }

  // Sort field validation
  if (sortBy && !VALID_SORT_FIELDS.includes(sortBy)) {
    errors.push(`Invalid sort field. Must be one of: ${VALID_SORT_FIELDS.join(', ')}`);
  }

  // Sort order validation
  if (sortOrder && !VALID_SORT_ORDERS.includes(sortOrder.toLowerCase())) {
    errors.push('Sort order must be asc or desc');
  }

  return { isValid: errors.length === 0, errors };
}

module.exports = { validateExperience, validateQueryParams, VALID_STATUSES };