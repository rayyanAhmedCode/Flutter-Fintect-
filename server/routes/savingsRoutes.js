const express = require('express');
const router = express.Router();
const savingsController = require('../controllers/savingsController');
const auth = require('../middleware/auth');

router.get('/', auth, savingsController.getSavingsGoals);
router.post('/', auth, savingsController.createSavingsGoal);
router.put('/:id', auth, savingsController.updateSavingsGoal);
router.delete('/:id', auth, savingsController.deleteSavingsGoal);

module.exports = router;
