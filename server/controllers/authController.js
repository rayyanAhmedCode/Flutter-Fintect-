const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const db = require('../config/db');
require('dotenv').config();

const JWT_SECRET = process.env.JWT_SECRET || 'super_secret_finsight_key_2026_luminous';
const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN || '30d';

exports.register = async (req, res) => {
  const { name, email, password, monthly_income } = req.body;

  if (!name || !email || !password) {
    return res.status(400).json({ success: false, message: 'Please provide name, email, and password.' });
  }

  try {
    // Check if user already exists
    const userExist = await db.query('SELECT * FROM users WHERE email = $1', [email.toLowerCase().trim()]);
    if (userExist.rows.length > 0) {
      return res.status(400).json({ success: false, message: 'An account with this email already exists.' });
    }

    // Hash password
    const saltRounds = 10;
    const passwordHash = await bcrypt.hash(password, saltRounds);
    const income = monthly_income ? parseFloat(monthly_income) : 0.00;

    // Insert user
    const result = await db.query(
      'INSERT INTO users (name, email, password_hash, monthly_income) VALUES ($1, $2, $3, $4) RETURNING id, name, email, monthly_income, created_at',
      [name.trim(), email.toLowerCase().trim(), passwordHash, income]
    );

    const newUser = result.rows[0];

    // Sign JWT
    const token = jwt.sign({ id: newUser.id }, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });

    // Seed empty default budgets and notifications for new user to avoid empty dashboard screens
    const currentMonth = new Date().toISOString().substring(0, 7); // YYYY-MM
    const defaultCategories = ['Shopping', 'Food', 'Transport', 'Housing', 'Entertainment', 'Groceries'];
    for (const category of defaultCategories) {
      await db.query(
        'INSERT INTO budgets (user_id, category, budget_limit, spent_amount, month) VALUES ($1, $2, $3, $4, $5) ON CONFLICT DO NOTHING',
        [newUser.id, category, 500.00, 0.00, currentMonth]
      );
    }

    await db.query(
      "INSERT INTO notifications (user_id, title, message, type) VALUES ($1, 'Account Created!', 'Welcome to FinSight Rayyan. Let us start optimizing your portfolio.', 'success')",
      [newUser.id]
    );

    return res.status(201).json({
      success: true,
      message: 'Account registered successfully.',
      token,
      user: {
        id: newUser.id,
        name: newUser.name,
        email: newUser.email,
        monthly_income: newUser.monthly_income,
        created_at: newUser.created_at
      }
    });

  } catch (err) {
    console.error('Registration error:', err);
    return res.status(500).json({ success: false, message: 'Server registration failed. Please try again.' });
  }
};

exports.login = async (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({ success: false, message: 'Please provide email and password.' });
  }

  try {
    const result = await db.query('SELECT * FROM users WHERE email = $1', [email.toLowerCase().trim()]);
    if (result.rows.length === 0) {
      return res.status(401).json({ success: false, message: 'Invalid email or password.' });
    }

    const user = result.rows[0];

    // Check password
    const isMatch = await bcrypt.compare(password, user.password_hash);
    if (!isMatch) {
      return res.status(401).json({ success: false, message: 'Invalid email or password.' });
    }

    // Sign JWT
    const token = jwt.sign({ id: user.id }, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });

    return res.status(200).json({
      success: true,
      message: 'Login successful.',
      token,
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        monthly_income: parseFloat(user.monthly_income),
        created_at: user.created_at
      }
    });

  } catch (err) {
    console.error('Login error:', err);
    return res.status(500).json({ success: false, message: 'Server login failed. Please try again.' });
  }
};

exports.logout = async (req, res) => {
  // Since JWT is stateless, we can confirm success and let the client drop the stored token
  return res.status(200).json({
    success: true,
    message: 'Logged out successfully.'
  });
};

exports.getMe = async (req, res) => {
  try {
    const result = await db.query(
      'SELECT id, name, email, monthly_income, created_at FROM users WHERE id = $1',
      [req.user.id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'User not found.' });
    }

    const user = result.rows[0];
    user.monthly_income = parseFloat(user.monthly_income);

    return res.status(200).json({
      success: true,
      user
    });
  } catch (err) {
    console.error('Get profile error:', err);
    return res.status(500).json({ success: false, message: 'Failed to retrieve profile.' });
  }
};

exports.updateProfile = async (req, res) => {
  const { name, monthly_income } = req.body;

  try {
    const currentUserRes = await db.query('SELECT * FROM users WHERE id = $1', [req.user.id]);
    if (currentUserRes.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'User not found.' });
    }

    const currentName = name !== undefined ? name : currentUserRes.rows[0].name;
    const currentIncome = monthly_income !== undefined ? parseFloat(monthly_income) : parseFloat(currentUserRes.rows[0].monthly_income);

    await db.query(
      'UPDATE users SET name = $1, monthly_income = $2 WHERE id = $3',
      [currentName, currentIncome, req.user.id]
    );

    return res.status(200).json({
      success: true,
      message: 'Profile updated successfully.',
      user: {
        id: req.user.id,
        name: currentName,
        email: currentUserRes.rows[0].email,
        monthly_income: currentIncome,
        created_at: currentUserRes.rows[0].created_at
      }
    });
  } catch (err) {
    console.error('Update profile error:', err);
    return res.status(500).json({ success: false, message: 'Failed to update profile.' });
  }
};
