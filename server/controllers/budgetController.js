const db = require('../config/db');

exports.getBudgets = async (req, res) => {
  try {
    const month = req.query.month || new Date().toISOString().substring(0, 7); // Format: YYYY-MM
    
    // Fetch budgets
    const budgetsRes = await db.query(
      'SELECT * FROM budgets WHERE user_id = $1 AND month = $2',
      [req.user.id, month]
    );

    // If no budgets exist for this month, auto-initialize them to avoid blank pages
    if (budgetsRes.rows.length === 0) {
      const defaultCategories = ['Shopping', 'Food', 'Transport', 'Housing', 'Entertainment', 'Groceries'];
      const budgets = [];

      for (const cat of defaultCategories) {
        // Find existing transaction expenses for this category and month to seed spent_amount
        const txRes = await db.query(
          "SELECT COALESCE(SUM(amount), 0) as spent FROM transactions WHERE user_id = $1 AND type = 'expense' AND category = $2 AND STRFTIME('%Y-%m', date) = $3",
          [req.user.id, cat, month]
        ).catch(async () => {
          // If in Postgres mode, use matching date truncation
          return await db.query(
            "SELECT COALESCE(SUM(amount), 0) as spent FROM transactions WHERE user_id = $1 AND type = 'expense' AND category = $2 AND TO_CHAR(date, 'YYYY-MM') = $3",
            [req.user.id, cat, month]
          );
        });

        const spent = parseFloat(txRes.rows[0].spent || 0);
        const limit = cat === 'Housing' ? 1500.00 : 500.00;

        const insertRes = await db.query(
          'INSERT INTO budgets (user_id, category, budget_limit, spent_amount, month) VALUES ($1, $2, $3, $4, $5) RETURNING *',
          [req.user.id, cat, limit, spent, month]
        );
        budgets.push({
          ...insertRes.rows[0],
          budget_limit: parseFloat(insertRes.rows[0].budget_limit),
          spent_amount: parseFloat(insertRes.rows[0].spent_amount)
        });
      }

      return res.status(200).json({ success: true, budgets });
    }

    const budgets = budgetsRes.rows.map(b => ({
      ...b,
      budget_limit: parseFloat(b.budget_limit),
      spent_amount: parseFloat(b.spent_amount)
    }));

    return res.status(200).json({ success: true, budgets });
  } catch (err) {
    console.error('Fetch budgets error:', err);
    return res.status(500).json({ success: false, message: 'Failed to retrieve budgets.' });
  }
};

exports.setBudget = async (req, res) => {
  const { category, budget_limit, month } = req.body;

  if (!category || budget_limit === undefined) {
    return res.status(400).json({ success: false, message: 'Please provide category and budget limit.' });
  }

  const limitVal = parseFloat(budget_limit);
  if (limitVal < 0) {
    return res.status(400).json({ success: false, message: 'Budget limit cannot be negative.' });
  }

  const monthStr = month || new Date().toISOString().substring(0, 7);

  try {
    // Check if a budget already exists
    const checkRes = await db.query(
      'SELECT * FROM budgets WHERE user_id = $1 AND category = $2 AND month = $3',
      [req.user.id, category, monthStr]
    );

    let budget;

    if (checkRes.rows.length > 0) {
      // Update
      const updateRes = await db.query(
        'UPDATE budgets SET budget_limit = $1 WHERE id = $2 RETURNING *',
        [limitVal, checkRes.rows[0].id]
      );
      budget = updateRes.rows[0];
    } else {
      // Insert new one, check transaction spent amount first
      const txRes = await db.query(
        "SELECT COALESCE(SUM(amount), 0) as spent FROM transactions WHERE user_id = $1 AND type = 'expense' AND category = $2 AND STRFTIME('%Y-%m', date) = $3",
        [req.user.id, category, monthStr]
      ).catch(async () => {
        return await db.query(
          "SELECT COALESCE(SUM(amount), 0) as spent FROM transactions WHERE user_id = $1 AND type = 'expense' AND category = $2 AND TO_CHAR(date, 'YYYY-MM') = $3",
          [req.user.id, category, monthStr]
        );
      });

      const spent = parseFloat(txRes.rows[0].spent || 0);

      const insertRes = await db.query(
        'INSERT INTO budgets (user_id, category, budget_limit, spent_amount, month) VALUES ($1, $2, $3, $4, $5) RETURNING *',
        [req.user.id, category, limitVal, spent, monthStr]
      );
      budget = insertRes.rows[0];
    }

    budget.budget_limit = parseFloat(budget.budget_limit);
    budget.spent_amount = parseFloat(budget.spent_amount);

    return res.status(200).json({
      success: true,
      message: 'Budget limit configured successfully.',
      budget
    });
  } catch (err) {
    console.error('Configure budget error:', err);
    return res.status(500).json({ success: false, message: 'Failed to configure budget.' });
  }
};
