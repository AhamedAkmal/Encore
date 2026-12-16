const sessionService = require('../services/sessionService');
const { validateSession } = require('../validators/sessionValidator');

function getSessions(req, res, next) {
  try {
    const sessions = sessionService.getSessions(req.user.userId);
    res.status(200).json({ success: true, data: sessions });
  } catch (error) {
    next(error);
  }
}

function getSessionsByExperience(req, res, next) {
  try {
    const sessions = sessionService.getSessionsByExperience(req.params.experienceId, req.user.userId);
    res.status(200).json({ success: true, data: sessions });
  } catch (error) {
    next(error);
  }
}

function getSessionById(req, res, next) {
  try {
    const session = sessionService.getSessionById(req.params.id, req.user.userId);
    res.status(200).json({ success: true, data: session });
  } catch (error) {
    next(error);
  }
}

function createSession(req, res, next) {
  try {
    const validation = validateSession(req.body, true);
    if (!validation.isValid) {
      return res.status(400).json({
        success: false,
        error: { code: 'VALIDATION_ERROR', message: 'Session validation failed', details: validation.errors },
      });
    }
    const session = sessionService.createSession(req.user.userId, req.body);
    res.status(201).json({ success: true, data: session });
  } catch (error) {
    next(error);
  }
}

function updateSession(req, res, next) {
  try {
    const validation = validateSession(req.body, false);
    if (!validation.isValid) {
      return res.status(400).json({
        success: false,
        error: { code: 'VALIDATION_ERROR', message: 'Session validation failed', details: validation.errors },
      });
    }
    const session = sessionService.updateSession(req.params.id, req.user.userId, req.body);
    res.status(200).json({ success: true, data: session });
  } catch (error) {
    next(error);
  }
}

function deleteSession(req, res, next) {
  try {
    const result = sessionService.deleteSession(req.params.id, req.user.userId);
    res.status(200).json({ success: true, data: result });
  } catch (error) {
    next(error);
  }
}

module.exports = {
  getSessions,
  getSessionsByExperience,
  getSessionById,
  createSession,
  updateSession,
  deleteSession,
};