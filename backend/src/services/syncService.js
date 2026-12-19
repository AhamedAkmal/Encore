const categoryRepository = require('../repositories/categoryRepository');
const experienceRepository = require('../repositories/experienceRepository');
const sessionRepository = require('../repositories/sessionRepository');
const reviewRepository = require('../repositories/reviewRepository');

async function pullAll(userId, since) {
  const [categories, experiences, sessionLogs, reviews] = await Promise.all([
    categoryRepository.findForSync(userId, since),
    experienceRepository.findForSync(userId, since),
    sessionRepository.findForSync(userId, since),
    reviewRepository.findForSync(userId, since),
  ]);
  return {
    categories,
    experiences,
    session_logs: sessionLogs,
    reviews,
    server_time: new Date().toISOString(),
  };
}

async function processPush(userId, operations) {
  const results = [];

  for (const op of operations) {
    try {
      const result = await _applyOperation(userId, op);
      results.push({
        operation_id: op.id,
        status: 'success',
        data: result,
      });
    } catch (error) {
      const isPermanent = error.statusCode >= 400 && error.statusCode < 500;
      results.push({
        operation_id: op.id,
        status: isPermanent ? 'permanent_failure' : 'retryable_failure',
        error: {
          code: error.code || 'UNKNOWN',
          message: error.message,
          statusCode: error.statusCode || 500,
        },
      });
    }
  }

  return results;
}

async function _applyOperation(userId, op) {
  const { entity_type, entity_id, operation, payload } = op;
  const data = payload ? JSON.parse(payload) : {};

  switch (entity_type) {
    case 'category':
      return _applyCategory(userId, entity_id, operation, data);
    case 'experience':
      return _applyExperience(userId, entity_id, operation, data);
    case 'session':
      return _applySession(userId, entity_id, operation, data);
    case 'review':
      return _applyReview(userId, entity_id, operation, data);
    default:
      throw Object.assign(new Error('Unknown entity type'), {
        statusCode: 400,
        code: 'UNKNOWN_ENTITY',
      });
  }
}

async function _applyCategory(userId, id, operation, data) {
  if (operation === 'create') {
    return categoryRepository.createWithId(userId, id, {
      name: data.name,
      description: data.description,
      iconName: data.icon_name,
      colorCode: data.color_code,
    });
  }
  if (operation === 'update') {
    return categoryRepository.update(id, userId, {
      name: data.name,
      description: data.description,
      iconName: data.icon_name,
      colorCode: data.color_code,
    });
  }
  if (operation === 'delete') {
    await categoryRepository.softDelete(id, userId);
    return { deleted: true };
  }
  throw Object.assign(new Error('Unknown operation'), { statusCode: 400, code: 'UNKNOWN_OPERATION' });
}

async function _applyExperience(userId, id, operation, data) {
  if (operation === 'create') {
    return experienceRepository.createWithId(userId, id, {
      category_id: data.category_id,
      title: data.title,
      description: data.description,
      status: data.status,
      planned_date: data.planned_date,
      is_favourite: data.is_favourite,
    });
  }
  if (operation === 'update') {
    return experienceRepository.update(id, userId, {
      category_id: data.category_id,
      title: data.title,
      description: data.description,
      status: data.status,
      planned_date: data.planned_date,
      is_favourite: data.is_favourite,
    });
  }
  if (operation === 'delete') {
    await experienceRepository.softDelete(id, userId);
    return { deleted: true };
  }
  throw Object.assign(new Error('Unknown operation'), { statusCode: 400, code: 'UNKNOWN_OPERATION' });
}

async function _applySession(userId, id, operation, data) {
  if (operation === 'create') {
    return sessionRepository.createWithId(userId, id, {
      experience_id: data.experience_id,
      session_date: data.session_date,
      duration_minutes: data.duration_minutes,
      mood_rating: data.mood_rating,
      notes: data.notes,
    });
  }
  if (operation === 'update') {
    return sessionRepository.update(id, userId, {
      session_date: data.session_date,
      duration_minutes: data.duration_minutes,
      mood_rating: data.mood_rating,
      notes: data.notes,
    });
  }
  if (operation === 'delete') {
    await sessionRepository.softDelete(id, userId);
    return { deleted: true };
  }
  throw Object.assign(new Error('Unknown operation'), { statusCode: 400, code: 'UNKNOWN_OPERATION' });
}

async function _applyReview(userId, id, operation, data) {
  if (operation === 'create' || operation === 'update') {
    return reviewRepository.upsertForExperience(data.experience_id, userId, {
      rating: data.rating,
      comment: data.comment,
    });
  }
  if (operation === 'delete') {
    await reviewRepository.softDeleteByExperience(data.experience_id, userId);
    return { deleted: true };
  }
  throw Object.assign(new Error('Unknown operation'), { statusCode: 400, code: 'UNKNOWN_OPERATION' });
}

module.exports = { pullAll, processPush };