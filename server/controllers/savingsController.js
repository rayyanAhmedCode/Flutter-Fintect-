const db = require('../config/db');

exports.getSavingsGoals = async (req, res) => {
  try {
    const result = await db.query(
      'SELECT * FROM savings_goals WHERE user_id = $1 ORDER BY id ASC',
      [req.user.id]
    );

    const goals = result.rows.map(g => ({
      ...g,
      target_amount: parseFloat(g.target_amount),
      saved_amount: parseFloat(g.saved_amount)
    }));

    return res.status(200).json({ success: true, goals });
  } catch (err) {
    console.error('Fetch savings goals error:', err);
    return res.status(500).json({ success: false, message: 'Failed to retrieve savings goals.' });
  }
};

exports.createSavingsGoal = async (req, res) => {
  const { title, target_amount, saved_amount, deadline } = req.body;

  if (!title || !target_amount || !deadline) {
    return res.status(400).json({ 
      success: false, 
      message: 'Please provide savings goal title, target amount, and deadline.' 
    });
  }

  const targetVal = parseFloat(target_amount);
  const savedVal = saved_amount ? parseFloat(saved_amount) : 0.00;

  if (targetVal <= 0) {
    return res.status(400).json({ success: false, message: 'Target amount must be greater than zero.' });
  }

  if (savedVal < 0) {
    return res.status(400).json({ success: false, message: 'Saved amount cannot be negative.' });
  }

  try {
    const result = await db.query(
      'INSERT INTO savings_goals (user_id, title, target_amount, saved_amount, deadline) VALUES ($1, $2, $3, $4, $5) RETURNING *',
      [req.user.id, title, targetVal, savedVal, deadline]
    );

    const newGoal = result.rows[0];
    newGoal.target_amount = parseFloat(newGoal.target_amount);
    newGoal.saved_amount = parseFloat(newGoal.saved_amount);

    // If initial savings achieves goal
    if (savedVal >= targetVal) {
      await db.query(
        "INSERT INTO notifications (user_id, title, message, type) VALUES ($1, $2, $3, 'goal')",
        [
          req.user.id,
          'Savings Goal Achieved!',
          `Incredible! You have reached your saving goal of $${targetVal.toFixed(2)} for "${title}"!`
        ]
      );
    }

    return res.status(201).json({
      success: true,
      message: 'Savings goal created successfully.',
      goal: newGoal
    });
  } catch (err) {
    console.error('Create savings goal error:', err);
    return res.status(500).json({ success: false, message: 'Failed to create savings goal.' });
  }
};

exports.updateSavingsGoal = async (req, res) => {
  const { id } = req.params;
  const { saved_amount, title, target_amount, deadline } = req.body;

  try {
    const goalRes = await db.query(
      'SELECT * FROM savings_goals WHERE id = $1 AND user_id = $2',
      [id, req.user.id]
    );

    if (goalRes.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Savings goal not found.' });
    }

    const currentGoal = goalRes.rows[0];
    const prevSaved = parseFloat(currentGoal.saved_amount);
    const target = target_amount !== undefined ? parseFloat(target_amount) : parseFloat(currentGoal.target_amount);
    const newSaved = saved_amount !== undefined ? parseFloat(saved_amount) : prevSaved;
    const currentTitle = title || currentGoal.title;
    const currentDeadline = deadline || currentGoal.deadline;

    const updateRes = await db.query(
      'UPDATE savings_goals SET title = $1, target_amount = $2, saved_amount = $3, deadline = $4 WHERE id = $5 RETURNING *',
      [currentTitle, target, newSaved, currentDeadline, id]
    );

    const updatedGoal = updateRes.rows[0];
    updatedGoal.target_amount = parseFloat(updatedGoal.target_amount);
    updatedGoal.saved_amount = parseFloat(updatedGoal.saved_amount);

    // If goal newly completed, create notification alert
    if (newSaved >= target && prevSaved < target) {
      await db.query(
        "INSERT INTO notifications (user_id, title, message, type) VALUES ($1, $2, $3, 'goal')",
        [
          req.user.id,
          'Savings Goal Achieved! 🏆',
          `Outstanding job! You have fully hit your saving target of $${target.toFixed(2)} for "${currentTitle}"!`
        ]
      );
    }

    return res.status(200).json({
      success: true,
      message: 'Savings goal updated successfully.',
      goal: updatedGoal
    });

  } catch (err) {
    console.error('Update savings goal error:', err);
    return res.status(500).json({ success: false, message: 'Failed to update savings goal.' });
  }
};

exports.deleteSavingsGoal = async (req, res) => {
  const { id } = req.params;

  try {
    const checkRes = await db.query(
      'SELECT * FROM savings_goals WHERE id = $1 AND user_id = $2',
      [id, req.user.id]
    );

    if (checkRes.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Savings goal not found.' });
    }

    await db.query('DELETE FROM savings_goals WHERE id = $1', [id]);

    return res.status(200).json({
      success: true,
      message: 'Savings goal deleted successfully.'
    });
  } catch (err) {
    console.error('Delete savings goal error:', err);
    return res.status(500).json({ success: false, message: 'Failed to delete savings goal.' });
  }
};
