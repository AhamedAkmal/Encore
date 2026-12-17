const dashboardRepository = require('../repositories/dashboardRepository');

function getSummary(userId) {
  const stats = dashboardRepository.getStatistics(userId);
  const averageRating = dashboardRepository.getAverageRating(userId);
  const recentSessions = dashboardRepository.getRecentSessions(userId, 5);

  return {
    statistics: {
      totalExperiences: stats.total_experiences,
      completedExperiences: stats.completed_experiences,
      plannedExperiences: stats.planned_experiences,
      averageRating: averageRating,
    },
    recentSessions: recentSessions,
    pendingSyncCount: null,
  };
}

module.exports = { getSummary };