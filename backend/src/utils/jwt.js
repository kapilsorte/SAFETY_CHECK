const jwt = require('jsonwebtoken');
const bcrypt = require('bcrypt');
const env = require('../config/env');

exports.generateTokens = (userId) => {
  const accessToken = jwt.sign(
    { sub: userId, type: 'access' },
    env.jwt.accessSecret,
    { expiresIn: env.jwt.accessExpiresIn }
  );

  const refreshToken = jwt.sign(
    { sub: userId, type: 'refresh' },
    env.jwt.refreshSecret,
    { expiresIn: env.jwt.refreshExpiresIn }
  );

  return { accessToken, refreshToken };
};

exports.hashToken = async (token) => {
  return await bcrypt.hash(token, 10);
};