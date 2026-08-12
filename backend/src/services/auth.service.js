const User = require('../models/User');
const Session = require('../models/Session');
const { generateTokens, hashToken } = require('../utils/jwt');
const env = require('../config/env');

const findOrCreateUser = async (identifierData) => {
  let user;

  if (identifierData.email) {
    user = await User.findOne({ email: identifierData.email });
  } else if (identifierData.phoneNumber) {
    user = await User.findOne({ phoneNumber: identifierData.phoneNumber });
  } else if (identifierData.googleId) {
    user = await User.findOne({ googleId: identifierData.googleId });
  }

  if (!user) {
    user = await User.create(identifierData);
  } else {
    // Update missing fields if linking occurs
    if (identifierData.email && !user.email) user.email = identifierData.email;
    if (identifierData.googleId && !user.googleId) user.googleId = identifierData.googleId;

    if (identifierData.emailVerified) user.emailVerified = true;
    if (identifierData.phoneVerified) user.phoneVerified = true;

    await user.save();
  }

  user.lastLoginAt = new Date();
  await user.save();
  return user;
};

const createSessionAndTokens = async (userId, deviceId) => {
  const { accessToken, refreshToken } = generateTokens(userId);
  const refreshTokenHash = await hashToken(refreshToken);

  const expiresAt = new Date();
  expiresAt.setDate(expiresAt.getDate() + 30); // 30 days based on your env config

  await Session.create({
    userId,
    refreshTokenHash,
    deviceId,
    expiresAt,
  });

  return { accessToken, refreshToken };
};

module.exports = { findOrCreateUser, createSessionAndTokens };