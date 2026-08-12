const crypto = require('crypto');
const bcrypt = require('bcrypt');
const Otp = require('../models/Otp');
const env = require('../config/env');

const generateSecureOtp = () => {
  return crypto.randomInt(100000, 999999).toString();
};

const createAndStoreOtp = async (identifier, identifierType) => {
  const otp = generateSecureOtp();
  const otpHash = await bcrypt.hash(otp, 10);

  const expiresAt = new Date();
  expiresAt.setMinutes(expiresAt.getMinutes() + env.otp.expiresInMins);

  // Invalidate previous active OTPs for this identifier
  await Otp.updateMany({ identifier, used: false }, { used: true });

  await Otp.create({
    identifier,
    identifierType,
    otpHash,
    expiresAt,
  });

  return otp;
};

const verifyStoredOtp = async (identifier, rawOtp) => {
  const otpRecord = await Otp.findOne({
    identifier,
    used: false,
    expiresAt: { $gt: new Date() }
  }).sort({ createdAt: -1 });

  if (!otpRecord) throw new Error('OTP_EXPIRED_OR_INVALID');

  if (otpRecord.attempts >= otpRecord.maxAttempts) {
    otpRecord.used = true;
    await otpRecord.save();
    throw new Error('OTP_ATTEMPTS_EXCEEDED');
  }

  const isValid = await bcrypt.compare(rawOtp, otpRecord.otpHash);

  if (!isValid) {
    otpRecord.attempts += 1;
    await otpRecord.save();
    throw new Error('INVALID_OTP');
  }

  otpRecord.used = true;
  await otpRecord.save();

  return true;
};

module.exports = { createAndStoreOtp, verifyStoredOtp };