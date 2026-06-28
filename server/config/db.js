const { Pool } = require('pg');
const sqlite3 = require('sqlite3').verbose();
const fs = require('fs');
const path = require('path');
require('dotenv').config();

const dbType = process.env.DB_TYPE || 'sqlite';
let db;
let pool;

if (dbType === 'postgres') {
  console.log('🔌 Connecting to PostgreSQL database...');
  pool = new Pool({
    host: process.env.DB_HOST || 'localhost',
    port: process.env.DB_PORT || 5432,
    user: process.env.DB_USER || 'postgres',
    password: process.env.DB_PASSWORD || 'postgres',
    database: process.env.DB_NAME || 'finsight',
  });
} else {
  console.log('🔌 Connecting to local SQLite database (Zero-Config Fallback)...');
  const sqliteDbPath = path.join(__dirname, '../finsight.sqlite');
  db = new sqlite3.Database(sqliteDbPath);
}

// Helper to check and run migrations
async function runMigrations() {
  try {
    const usersTableCheck = await query(
      dbType === 'postgres'
        ? "SELECT tablename FROM pg_tables WHERE schemaname = 'public' AND tablename = 'users';"
        : "SELECT name FROM sqlite_master WHERE type='table' AND name='users';"
    );

    if (usersTableCheck.rows.length === 0) {
      console.log('📦 Database tables not found. Running migrations...');
      
      const schemaPath = path.join(__dirname, 'schema.sql');
      const seedPath = path.join(__dirname, 'seed.sql');
      
      const schemaSql = fs.readFileSync(schemaPath, 'utf8');
      const seedSql = fs.readFileSync(seedPath, 'utf8');

      if (dbType === 'postgres') {
        await pool.query(schemaSql);
        console.log('✅ PostgreSQL Schema loaded successfully.');
        await pool.query(seedSql);
        console.log('✅ PostgreSQL Seed data inserted successfully.');
      } else {
        // Convert Postgres SERIAL PRIMARY KEY to SQLite INTEGER PRIMARY KEY AUTOINCREMENT
        const sqliteSchemaSql = schemaSql.replace(/SERIAL PRIMARY KEY/gi, "INTEGER PRIMARY KEY AUTOINCREMENT");
        await runSqliteQueries(sqliteSchemaSql);
        console.log('✅ SQLite Schema loaded successfully.');
        
        // Convert Postgres date intervals to SQLite date arithmetic
        const sqliteSeedSql = seedSql
          .replace(/CURRENT_TIMESTAMP - INTERVAL '(\d+) days'/g, "datetime('now', '-$1 days')")
          .replace(/CURRENT_TIMESTAMP - INTERVAL '(\d+) hours'/g, "datetime('now', '-$1 hours')")
          .replace(/CURRENT_TIMESTAMP - INTERVAL '(\d+) day'/g, "datetime('now', '-$1 days')");

        await runSqliteQueries(sqliteSeedSql);
        console.log('✅ SQLite Seed data inserted successfully.');
      }
    } else {
      console.log('✅ Database is already initialized.');
    }
  } catch (err) {
    console.error('❌ Failed to run database migrations:', err);
  }
}

// SQLite helper to execute multi-statement SQL files
function runSqliteQueries(sqlContent) {
  return new Promise((resolve, reject) => {
    // Remove comments and split statements by semicolon
    const statements = sqlContent
      .replace(/--.*$/gm, '') // Remove single line comments
      .split(';')
      .map(s => s.trim())
      .filter(s => s.length > 0);

    db.serialize(() => {
      db.run('BEGIN TRANSACTION');
      for (const statement of statements) {
        db.run(statement, (err) => {
          if (err && !err.message.includes('UNIQUE constraint failed')) {
            console.error('SQLite execution error on statement:', statement);
            db.run('ROLLBACK');
            return reject(err);
          }
        });
      }
      db.run('COMMIT', (err) => {
        if (err) reject(err);
        else resolve();
      });
    });
  });
}

// Unified query wrapper that exposes the same API for Postgres and SQLite
function query(text, params = []) {
  return new Promise((resolve, reject) => {
    if (dbType === 'postgres') {
      pool.query(text, params, (err, res) => {
        if (err) reject(err);
        else resolve(res);
      });
    } else {
      // Convert Postgres parameterized placeholders ($1, $2) to SQLite format (?)
      const sqliteText = text.replace(/\$(\d+)/g, '?');
      const isSelect = 
        text.trim().toUpperCase().startsWith('SELECT') || 
        text.trim().toUpperCase().startsWith('WITH') || 
        text.trim().toUpperCase().includes('RETURNING');

      if (isSelect) {
        db.all(sqliteText, params, (err, rows) => {
          if (err) reject(err);
          else resolve({ rows });
        });
      } else {
        db.run(sqliteText, params, function (err) {
          if (err) reject(err);
          else {
            resolve({
              rows: [],
              insertId: this.lastID,
              changes: this.changes
            });
          }
        });
      }
    }
  });
}

module.exports = {
  query,
  runMigrations,
  dbType
};
