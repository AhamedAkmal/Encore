const sessionRepository = require('../repositories/sessionRepository');

function getSessions(userId) {
  return sessionRepository.findAllByUserId(userId);
}

function getSessionsByExperience(experienceId, userId) {
  const owns = sessionRepository.verifyExperienceOwnership(experienceId, userId);
  if (!owns) {
    const error = new Error('Experience not found');
    error.statusCode = 404;
    error.code = 'EXPERIENCE_NOT_FOUND';
    throw error;
  }
  return sessionRepository.findAllByExperienceId(experienceId, userId);
}

function getSessionById(id, userId) {
  const session = sessionRepository.findByIdAndUserId(id, userId);
  if (!session) {
    const error = new Error('Session not found');
    error.statusCode = 404;
    error.code = 'SESSION_NOT_FOUND';
    throw error;
  }
  return session;
}

function createSession(userId, data) {
  const owns = sessionRepository.verifyExperienceOwnership(data.experienceId, userId);
  if (!owns) {
    const error = new Error('Invalid experience or experience does not belong to you');
    error.statusCode = 400;
    error.code = 'INVALID_EXPERIENCE';
    throw error;
  }
  return sessionRepository.create(userId, data);
}

function updateSession(id, userId, data) {
  const existing = sessionRepository.findByIdAndUserId(id, userId);
  if (!existing) {
    const error = new Error('Session not found');
    error.statusCode = 404;
    error.code = 'SESSION_NOT_FOUND';
    throw error;
  }
  return sessionRepository.update(id, userId, data);
}

function deleteSession(id, userId) {
  const existing = sessionRepository.findByIdAndUserId(id, userId);
  if (!existing) {
    const error = new Error('Session not found');
    error.statusCode = 404;
    error.code = 'SESSION_NOT_FOUND';
    throw error;
  }
  const deleted = sessionRepository.softDelete(id, userId);
  if (!deleted) {
    const error = new Error('Failed to delete session');
    error.statusCode = 500;
    error.code = 'DELETE_FAILED';
    throw error;
  }
  return { success: true };
}

module.exports = {
  getSessions,
  getSessionsByExperience,
  getSessionById,
  createSession,
  updateSession,
  deleteSession,
};