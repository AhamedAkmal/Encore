function validateRegistration(body) {
  const errors = [];
  const { displayName, email, password, confirmPassword } = body;

  // Display name validation
  if (!displayName || typeof displayName !== 'string' || displayName.trim().length === 0) {
    errors.push('Display name is required');
  } else if (displayName.trim().length < 2 || displayName.trim().length > 50) {
    errors.push('Display name must be between 2 and 50 characters');
  }

  // Email validation
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  if (!email || typeof email !== 'string') {
    errors.push('Email is required');
  } else if (!emailRegex.test(email.trim())) {
    errors.push('Email format is invalid');
  }

  // Password validation
  if (!password || typeof password !== 'string') {
    errors.push('Password is required');
  } else if (password.length < 8) {
    errors.push('Password must be at least 8 characters');
  } else if (!/[A-Z]/.test(password)) {
    errors.push('Password must contain at least one uppercase letter');
  } else if (!/[a-z]/.test(password)) {
    errors.push('Password must contain at least one lowercase letter');
  } else if (!/[0-9]/.test(password)) {
    errors.push('Password must contain at least one number');
  }

  // Confirm password validation
  if (!confirmPassword || typeof confirmPassword !== 'string') {
    errors.push('Password confirmation is required');
  } else if (password !== confirmPassword) {
    errors.push('Passwords do not match');
  }

  return { isValid: errors.length === 0, errors };
}

function validateLogin(body) {
  const errors = [];
  const { email, password } = body;

  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  if (!email || typeof email !== 'string') {
    errors.push('Email is required');
  } else if (!emailRegex.test(email.trim())) {
    errors.push('Email format is invalid');
  }

  if (!password || typeof password !== 'string') {
    errors.push('Password is required');
  }

  return { isValid: errors.length === 0, errors };
}

module.exports = { validateRegistration, validateLogin };