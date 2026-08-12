const { OAuth2Client } = require('google-auth-library');
const env = require('../config/env');

const client = new OAuth2Client(env.google.clientId);

const verifyGoogleToken = async (idToken) => {
  try {
    const ticket = await client.verifyIdToken({
      idToken,
      audience: env.google.clientId,
    });
    return ticket.getPayload(); // Contains email, sub (googleId), etc.
  } catch (error) {
    throw new Error('Invalid Google ID Token');
  }
};

module.exports = { verifyGoogleToken };