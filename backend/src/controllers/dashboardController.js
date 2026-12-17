const dashboardService = require('../services/dashboardService');

function getSummary(req, res, next) {
  try {
    const summary = dashboardService.getSummary(req.user.userId);
    res.status(200).json({ success: true, data: summary });
  } catch (error) {
    next(error);
  }
}

module.exports = { getSummary };