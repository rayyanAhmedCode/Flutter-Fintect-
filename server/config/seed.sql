-- Seed initial test user: Rayyan (password: password123)
-- Bcrypt hash of 'password123'
INSERT INTO users (id, name, email, password_hash, monthly_income, created_at)
VALUES (
    1,
    'Rayyan',
    'rayyan@finsight.com',
    '$2b$10$K4rBscwep/NlsU9MpejOLeG1yA.bX7aJ0wU5G2j1W.R5.B.G71zN.',
    5000.00,
    CURRENT_TIMESTAMP
) ON CONFLICT (email) DO NOTHING;

-- Seed transaction history
-- Adding Income
INSERT INTO transactions (user_id, type, amount, category, notes, date, payment_method)
VALUES 
(1, 'income', 4500.00, 'Salary', 'Monthly paycheck', CURRENT_TIMESTAMP - INTERVAL '10 days', 'Direct Deposit'),
(1, 'income', 300.00, 'Freelance', 'UI Design Project', CURRENT_TIMESTAMP - INTERVAL '5 days', 'PayPal'),
(1, 'income', 200.00, 'Dividend', 'Quarterly payout', CURRENT_TIMESTAMP - INTERVAL '1 day', 'Chase Brokerage');

-- Adding Expenses
INSERT INTO transactions (user_id, type, amount, category, notes, date, payment_method)
VALUES 
(1, 'expense', 120.00, 'Shopping', 'Summer clothes at Zara', CURRENT_TIMESTAMP - INTERVAL '2 hours', 'Chase Credit Card'),
(1, 'expense', 18.00, 'Transport', 'Uber to office', CURRENT_TIMESTAMP - INTERVAL '4 hours', 'Chase Credit Card'),
(1, 'expense', 45.50, 'Food', 'Dinner with team at Ramen Place', CURRENT_TIMESTAMP - INTERVAL '1 day', 'Wells Fargo Debit'),
(1, 'expense', 15.00, 'Entertainment', 'Netflix Monthly Subscription', CURRENT_TIMESTAMP - INTERVAL '3 days', 'Wells Fargo Debit'),
(1, 'expense', 1200.00, 'Housing', 'Apartment Rent payment', CURRENT_TIMESTAMP - INTERVAL '8 days', 'Direct Debit'),
(1, 'expense', 85.00, 'Groceries', 'Whole Foods weekly shopping', CURRENT_TIMESTAMP - INTERVAL '6 days', 'Chase Credit Card'),
(1, 'expense', 65.00, 'Food', 'Sushi delivery', CURRENT_TIMESTAMP - INTERVAL '4 days', 'PayPal'),
(1, 'expense', 16.50, 'Transport', 'Lime Scooter ride', CURRENT_TIMESTAMP - INTERVAL '7 days', 'Apple Pay');

-- Seed budgets for current and next month (format: YYYY-MM)
-- Assuming current month is May 2026
INSERT INTO budgets (user_id, category, budget_limit, spent_amount, month)
VALUES 
(1, 'Shopping', 500.00, 120.00, '2026-05'),
(1, 'Food', 600.00, 110.50, '2026-05'),
(1, 'Transport', 200.00, 34.50, '2026-05'),
(1, 'Housing', 1500.00, 1200.00, '2026-05'),
(1, 'Entertainment', 100.00, 15.00, '2026-05'),
(1, 'Groceries', 400.00, 85.00, '2026-05')
ON CONFLICT (user_id, category, month) DO UPDATE 
SET budget_limit = EXCLUDED.budget_limit, spent_amount = EXCLUDED.spent_amount;

-- Seed Savings Goals
INSERT INTO savings_goals (user_id, title, target_amount, saved_amount, deadline)
VALUES 
(1, 'Tesla Model 3', 45000.00, 5000.00, '2027-12-31'),
(1, 'MacBook Pro M3 Max', 3500.00, 1800.00, '2026-08-30'),
(1, 'Emergency Fund', 10000.00, 4500.00, '2026-10-15');

-- Seed Notifications Center
INSERT INTO notifications (user_id, title, message, type, created_at)
VALUES 
(1, 'Welcome to FinSight!', 'Start tracking your expenses and manage budgets in real time.', 'success', CURRENT_TIMESTAMP - INTERVAL '9 days'),
(1, 'Housing Budget Limit Alert', 'You have spent 80% of your Monthly Housing budget ($1200 / $1500).', 'warning', CURRENT_TIMESTAMP - INTERVAL '8 days'),
(1, 'Goal Milestone Reached!', 'Congratulations! You are now halfway to saving for your MacBook Pro M3 Max!', 'goal', CURRENT_TIMESTAMP - INTERVAL '5 days'),
(1, 'AI Spending Insight', 'Your spending on Food is 12% lower than this time last week. Keep it up!', 'info', CURRENT_TIMESTAMP - INTERVAL '1 day');
