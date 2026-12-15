const userRepository = require('../repositories/userRepository');
const { hashPassword, comparePassword } = require('../utils/password');
const { generateToken } = require('../utils/jwt');

async function register(userData) {
  const { displayName, email, password } = userData;

  // Check if email already exists
  if (userRepository.emailExists(email)) {
    const error = new Error('Email address is already registered');
    error.statusCode = 409;
    error.code = 'EMAIL_ALREADY_EXISTS';
    throw error;
  }

  // Hash password
  const passwordHash = await hashPassword(password);

  // Create user
  const user = userRepository.create({
    displayName,
    email,
    passwordHash,
  });

  // Generate token for immediate login after registration
  const token = generateToken(user.id);

  // Return safe user object (no password hash)
  return {
    user: {
      id: user.id,
      email: user.email,
      displayName: user.display_name,
      createdAt: user.created_at,
    },
    token,
  };
}

async function login(email, password) {
  const user = userRepository.findByEmail(email);

  // Generic error message — do not reveal if email exists
  if (!user) {
    const error = new Error('Invalid email or password');
    error.statusCode = 401;
    error.code = 'INVALID_CREDENTIALS';
    throw error;
  }

  // Compare password
  const isMatch = await comparePassword(password, user.password_hash);
  if (!isMatch) {
    const error = new Error('Invalid email or password');
    error.statusCode = 401;
    error.code = 'INVALID_CREDENTIALS';
    throw error;
  }

  // Generate token
  const token = generateToken(user.id);

  // Return safe user object
  return {
    user: {
      id: user.id,
      email: user.email,
      displayName: user.display_name,
      createdAt: user.created_at,
    },
    token,
  };
}

function getCurrentUser(userId) {
  const user = userRepository.findById(userId);
  
  if (!user) {
    const error = new Error('User not found');
    error.statusCode = 404;
    error.code = 'USER_NOT_FOUND';
    throw error;
  }

  return {
    id: user.id,
    email: user.email,
    displayName: user.display_name,
    createdAt: user.created_at,
  };
}

module.exports = { register, login, getCurrentUser };