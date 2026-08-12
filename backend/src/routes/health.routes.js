const express = require('express');
const mongoose = require('mongoose');
const router = express.Router();

router.get('/', (req, res) => {
  res.status(200).json({
    success: true,
    message: 'API is running',
    data: {
      timestamp: new Date(),
      database: mongoose.connection.readyState === 1 ? 'connected' : 'disconnected'
    }
  });
});

module.exports = router;