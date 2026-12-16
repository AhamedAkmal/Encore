const sessionController = require('../controllers/sessionController');
const express = require('express');
const router = express.Router();
const experienceController = require('../controllers/experienceController');
const { authenticate } = require('../middleware/authMiddleware');

router.use(authenticate);

router.get('/', experienceController.getExperiences);
router.get('/:id', experienceController.getExperienceById);
router.get('/:experienceId/sessions', sessionController.getSessionsByExperience);
router.post('/', experienceController.createExperience);
router.put('/:id', experienceController.updateExperience);
router.delete('/:id', experienceController.deleteExperience);

module.exports = router;