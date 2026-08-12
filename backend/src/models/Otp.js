const mongoose = require('mongoose');
const env = require('../config/env');

const otpSchema = new mongoose.Schema({
  identifier: { type: String, required: true },
  identifierType: { type: String, enum: ['email', 'phone'], required: true },
  otpHash: { type: String, required: true },
  attempts: { type: Number, default: 0 },
  maxAttempts: { type: Number, default: env.otp.maxAttempts },
  used: { type: Boolean, default: false },
  expiresAt: { type: Date, required: true }
}, { timestamps: true });

// TTL Index to automatically delete expired OTPs
otpSchema.index({ expiresAt: 1 }, { expireAfterSeconds: 0 });

module.exports = mongoose.model('Otp', otpSchema);