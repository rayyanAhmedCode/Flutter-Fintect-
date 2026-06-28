const express = require('express');
const cors = require('cors');
const morgan = require('morgan');
const db = require('./config/db');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 5000;

// Enable CORS for mobile apps and web clients
app.use(cors());

// Parse incoming request JSON bodies
app.use(express.json());

// Log incoming request activities
app.use(morgan('dev'));

// Database self-healing startup migrations
db.runMigrations().then(() => {
  console.log('📦 Database checks complete. Server is ready.');
});

// Root check endpoint
app.get('/health', (req, res) => {
  res.status(200).json({ 
    success: true, 
    status: 'healthy', 
    timestamp: new Date(), 
    database: db.dbType 
  });
});

// Mount routes
app.use('/api/auth', require('./routes/authRoutes'));
app.use('/api/transactions', require('./routes/transactionRoutes'));
app.use('/api/budgets', require('./routes/budgetRoutes'));
app.use('/api/savings', require('./routes/savingsRoutes'));
app.use('/api/analytics', require('./routes/analyticsRoutes'));
app.use('/api/notifications', require('./routes/notificationRoutes'));

// Global error-handling middleware
app.use((err, req, res, next) => {
  console.error('🔥 Global Server Error:', err.message || err);
  res.status(500).json({ 
    success: false, 
    message: 'An unexpected internal server error occurred.' 
  });
});

// Start listening on 0.0.0.0 to support physical/emulated mobile devices
app.listen(PORT, '0.0.0.0', () => {
  console.log(`🚀 FinSight Backend running on http://0.0.0.0:${PORT}`);
  console.log(`📡 Health Check URL: http://localhost:${PORT}/health`);
});
