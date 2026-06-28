const db = require('./config/db');

async function verifyBackend() {
  console.log('🧪 Starting FinSight Fullstack Integration Verification...\n');

  try {
    // Run migrations first
    console.log('📦 Triggering self-healing database migrations...');
    await db.runMigrations();
    // 1. Connection check
    console.log('🔍 Checking Database Connectivity...');
    const nowRes = await db.query(
      db.dbType === 'postgres' ? 'SELECT NOW() as time' : "SELECT datetime('now') as time"
    );
    console.log(`✅ Database connection successful! Server time: ${nowRes.rows[0].time}`);

    // 2. User Seeding Check
    console.log('\n🔍 Verifying User Seeding records...');
    const userRes = await db.query('SELECT id, name, email, monthly_income FROM users WHERE email = $1', [
      'rayyan@finsight.com'
    ]);
    
    if (userRes.rows.length === 0) {
      throw new Error('Test user "rayyan@finsight.com" was not found in users table.');
    }
    const user = userRes.rows[0];
    console.log(`✅ Seed user validated: ${user.name} (${user.email}) - Baseline Income: \$${user.monthly_income}`);

    // 3. Transactions verification
    console.log('\n🔍 Fetching seeded transactions...');
    const txRes = await db.query('SELECT COUNT(*) as count, type FROM transactions WHERE user_id = $1 GROUP BY type', [
      user.id
    ]);
    txRes.rows.forEach(row => {
      console.log(`✅ Found ${row.count} seeded "${row.type}" records.`);
    });

    // 4. Budgets check
    console.log('\n🔍 Fetching seeded monthly category budgets...');
    const budgetRes = await db.query(
      'SELECT category, budget_limit, spent_amount FROM budgets WHERE user_id = $1',
      [user.id]
    );
    budgetRes.rows.forEach(b => {
      console.log(`✅ Category [${b.category}]: Spent \$${b.spent_amount} of \$${b.budget_limit} limit.`);
    });

    // 5. Savings Goal targets validation
    console.log('\n🔍 Checking active savings targets...');
    const savingsRes = await db.query(
      'SELECT title, target_amount, saved_amount FROM savings_goals WHERE user_id = $1',
      [user.id]
    );
    savingsRes.rows.forEach(goal => {
      const pct = ((goal.saved_amount / goal.target_amount) * 100).toFixed(0);
      console.log(`✅ Saving Target "${goal.title}": \$${goal.saved_amount} / \$${goal.target_amount} (${pct}%)`);
    });

    // 6. Security Notification feeds
    console.log('\n🔍 Reviewing active notifications center feed...');
    const noteRes = await db.query(
      'SELECT title, type, created_at FROM notifications WHERE user_id = $1 ORDER BY created_at DESC',
      [user.id]
    );
    noteRes.rows.forEach(note => {
      console.log(`✅ [${note.type.toUpperCase()}] Alert: "${note.title}"`);
    });

    console.log('\n🎉 ALL DATABASE SYSTEMS AND SEED LAYERS COMPLY SUCCESSFULLY!');
    process.exit(0);

  } catch (err) {
    console.error('\n❌ Verification Failed with Error:', err.message || err);
    process.exit(1);
  }
}

// Start checks
verifyBackend();
