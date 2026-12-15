function validateCategory(body) {
  const errors = [];
  const { name, description, iconName, colorCode } = body;

  // Name validation
  if (!name || typeof name !== 'string') {
    errors.push('Category name is required');
  } else {
    const trimmedName = name.trim();
    if (trimmedName.length === 0) {
      errors.push('Category name cannot be empty');
    } else if (trimmedName.length < 2) {
      errors.push('Category name must be at least 2 characters');
    } else if (trimmedName.length > 50) {
      errors.push('Category name must not exceed 50 characters');
    }
  }

  // Description validation (optional)
  if (description !== undefined && description !== null) {
    if (typeof description !== 'string') {
      errors.push('Description must be a string');
    } else if (description.length > 200) {
      errors.push('Description must not exceed 200 characters');
    }
  }

  // Icon name validation (optional)
  if (iconName !== undefined && iconName !== null) {
    if (typeof iconName !== 'string' || iconName.trim().length === 0) {
      errors.push('Icon name must be a non-empty string');
    }
  }

  // Color code validation (optional, hex format)
  if (colorCode !== undefined && colorCode !== null) {
    const hexRegex = /^#([A-Fa-f0-9]{6}|[A-Fa-f0-9]{3})$/;
    if (typeof colorCode !== 'string' || !hexRegex.test(colorCode)) {
      errors.push('Color code must be a valid hex color (e.g., #FF5733)');
    }
  }

  return { isValid: errors.length === 0, errors };
}

module.exports = { validateCategory };