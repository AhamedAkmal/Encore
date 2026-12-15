const authService = require('../services/authService');
const { validateRegistration, validateLogin } = require('../validators/authValidator');

async function register(req, res, next) {
  try {
    const validation = validateRegistration(req.body);
    if (!validation.isValid) {
      return res.status(400).json({
        success: false,
        error: {
          code: 'VALIDATION_ERROR',
          message: 'Registration validation failed',
          details: validation.errors,
        },
      });
    }

    const result = await authService.register(req.body);

    res.status(201).json({
      success: true,
      data: result,
    });
  } catch (error) {
    next(error);
  }
}


async function login(req, res, next) {
  try {
    const validation = validateLogin(req.body);
    if (!validation.isValid) {
      return res.status(400).json({
        success: false,
        error: {
          code: 'VALIDATION_ERROR',
          message: 'Login validation failed',
          details: validation.errors,
        },
      });
    }

    const { email, password } = req.body;
    const result = await authService.login(email, password);

    res.status(200).json({
      success: true,
      data: result,
    });
  } catch (error) {
    next(error);
  }
}

function getCurrentUser(req, res, next) {
  try {
    const user = authService.getCurrentUser(req.user.userId);
    
    res.status(200).json({
      success: true,
      data: user,
    });
  } catch (error) {
    next(error);
  }
}

module.exports = { register, login, getCurrentUser };