const sessionController = require('../controllers/sessionController');
const express = require('express');
const router = express.Router();
const experienceController = require('../controllers/experienceController');
const { authenticate } = require('../middleware/authMiddleware');
const reviewController = require('../controllers/reviewController');

router.use(authenticate);

router.get('/', experienceController.getExperiences);
router.get('/:id', experienceController.getExperienceById);
router.get('/:experienceId/sessions', sessionController.getSessionsByExperience);
router.post('/', experienceController.createExperience);
router.put('/:id', experienceController.updateExperience);
router.delete('/:id', experienceController.deleteExperience);

router.get('/:id/review', reviewController.getReview);
router.put('/:id/review', reviewController.upsertReview);
router.delete('/:id/review', reviewController.deleteReview);

module.exports = router;