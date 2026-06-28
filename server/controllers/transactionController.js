const db = require('../config/db');

exports.getTransactions = async (req, res) => {
  try {
    const { type, category, search } = req.query;
    let queryText = 'SELECT * FROM transactions WHERE user_id = $1';
    const params = [req.user.id];
    let paramIndex = 2;

    if (type) {
      queryText += ` AND type = $${paramIndex}`;
      params.push(type);
      paramIndex++;
    }

    if (category) {
      queryText += ` AND category = $${paramIndex}`;
      params.push(category);
      paramIndex++;
    }

    if (search) {
      queryText += ` AND (notes ILIKE $${paramIndex} OR category ILIKE $${paramIndex})`;
      params.push(`%${search}%`);
      paramIndex++;
    }

    queryText += ' ORDER BY date DESC';

    const result = await db.query(queryText, params);
    
    // Format numeric columns to floats
    const transactions = result.rows.map(t => ({
      ...t,
      amount: parseFloat(t.amount)
    }));

    return res.status(200).json({ success: true, transactions });
  } catch (err) {
    console.error('Fetch transactions error:', err);
    return res.status(500).json({ success: false, message: 'Failed to retrieve transactions.' });
  }
};

exports.getTransactionById = async (req, res) => {
  const { id } = req.params;

  try {
    const result = await db.query(
      'SELECT * FROM transactions WHERE id = $1 AND user_id = $2',
      [id, req.user.id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Transaction not found.' });
    }

    const transaction = result.rows[0];
    transaction.amount = parseFloat(transaction.amount);

    return res.status(200).json({ success: true, transaction });
  } catch (err) {
    console.error('Fetch transaction details error:', err);
    return res.status(500).json({ success: false, message: 'Failed to retrieve transaction details.' });
  }
};

exports.createTransaction = async (req, res) => {
  const { type, amount, category, notes, date, payment_method } = req.body;

  if (!type || !amount || !category) {
    return res.status(400).json({ 
      success: false, 
      message: 'Please provide transaction type, amount, and category.' 
    });
  }

  if (parseFloat(amount) <= 0) {
    return res.status(400).json({ 
      success: false, 
      message: 'Amount must be greater than zero.' 
    });
  }

  try {
    const txDate = date ? new Date(date) : new Date();
    const formattedDate = txDate.toISOString();
    const monthStr = txDate.toISOString().substring(0, 7); // Format: YYYY-MM
    const txAmount = parseFloat(amount);

    // Insert transaction
    const result = await db.query(
      'INSERT INTO transactions (user_id, type, amount, category, notes, date, payment_method) VALUES ($1, $2, $3, $4, $5, $6, $7) RETURNING *',
      [req.user.id, type, txAmount, category, notes || '', formattedDate, payment_method || 'Cash']
    );

    const newTx = result.rows[0];
    newTx.amount = parseFloat(newTx.amount);

    // Handle Budget sync if it is an expense
    if (type === 'expense') {
      // Find or create a budget for this category and month
      const budgetRes = await db.query(
        'SELECT * FROM budgets WHERE user_id = $1 AND category = $2 AND month = $3',
        [req.user.id, category, monthStr]
      );

      if (budgetRes.rows.length > 0) {
        const budget = budgetRes.rows[0];
        const newSpent = parseFloat(budget.spent_amount) + txAmount;
        
        await db.query(
          'UPDATE budgets SET spent_amount = $1 WHERE id = $2',
          [newSpent, budget.id]
        );

        // Check if budget limit is exceeded
        const limit = parseFloat(budget.budget_limit);
        if (newSpent > limit) {
          // Generate notification
          await db.query(
            "INSERT INTO notifications (user_id, title, message, type) VALUES ($1, $2, $3, 'warning')",
            [
              req.user.id,
              `${category} Budget Exceeded!`,
              `Alert: You have spent $${newSpent.toFixed(2)} on ${category}, exceeding your monthly limit of $${limit.toFixed(2)}.`
            ]
          );
        }
      } else {
        // Create an active auto-generated budget if not existing to prevent dashboard failures
        await db.query(
          'INSERT INTO budgets (user_id, category, budget_limit, spent_amount, month) VALUES ($1, $2, $3, $4, $5)',
          [req.user.id, category, 500.00, txAmount, monthStr]
        );
      }
    }

    return res.status(201).json({
      success: true,
      message: 'Transaction recorded successfully.',
      transaction: newTx
    });

  } catch (err) {
    console.error('Create transaction error:', err);
    return res.status(500).json({ success: false, message: 'Failed to record transaction.' });
  }
};

exports.deleteTransaction = async (req, res) => {
  const { id } = req.params;

  try {
    // Check if transaction exists
    const checkRes = await db.query(
      'SELECT * FROM transactions WHERE id = $1 AND user_id = $2',
      [id, req.user.id]
    );

    if (checkRes.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Transaction not found.' });
    }

    const tx = checkRes.rows[0];
    const txAmount = parseFloat(tx.amount);
    const monthStr = new Date(tx.date).toISOString().substring(0, 7);

    // Delete transaction
    await db.query('DELETE FROM transactions WHERE id = $1', [id]);

    // Revert budget spent amount if it was an expense
    if (tx.type === 'expense') {
      const budgetRes = await db.query(
        'SELECT * FROM budgets WHERE user_id = $1 AND category = $2 AND month = $3',
        [req.user.id, tx.category, monthStr]
      );

      if (budgetRes.rows.length > 0) {
        const budget = budgetRes.rows[0];
        const newSpent = Math.max(0, parseFloat(budget.spent_amount) - txAmount);
        
        await db.query(
          'UPDATE budgets SET spent_amount = $1 WHERE id = $2',
          [newSpent, budget.id]
        );
      }
    }

    return res.status(200).json({
      success: true,
      message: 'Transaction deleted successfully.'
    });

  } catch (err) {
    console.error('Delete transaction error:', err);
    return res.status(500).json({ success: false, message: 'Failed to delete transaction.' });
  }
};
