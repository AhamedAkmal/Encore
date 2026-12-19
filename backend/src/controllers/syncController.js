const syncService = require('../services/syncService');

async function pull(req, res, next) {
  try {
    const userId = req.user.userId;
    const since = req.query.since || '1970-01-01T00:00:00.000Z';
    const data = await syncService.pullAll(userId, since);
    res.status(200).json({ success: true, data });
  } catch (error) {
    next(error);
  }
}

async function push(req, res, next) {
  try {
    const userId = req.user.userId;
    const operations = req.body.operations;
    if (!Array.isArray(operations)) {
      return res.status(400).json({
        success: false,
        error: { code: 'VALIDATION_ERROR', message: 'operations must be an array' },
      });
    }
    const results = await syncService.processPush(userId, operations);
    res.status(200).json({ success: true, results });
  } catch (error) {
    next(error);
  }
}

module.exports = { pull, push };