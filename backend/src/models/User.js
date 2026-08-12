const mongoose = require('mongoose');

const userSchema = new mongoose.Schema({
  email: { type: String, sparse: true, unique: true, lowercase: true },
  phoneNumber: { type: String, sparse: true, unique: true },
  googleId: { type: String, sparse: true, unique: true },
  emailVerified: { type: Boolean, default: false },
  phoneVerified: { type: Boolean, default: false },
  isActive: { type: Boolean, default: true },
  lastLoginAt: { type: Date }
}, { timestamps: true });

module.exports = mongoose.model('User', userSchema);