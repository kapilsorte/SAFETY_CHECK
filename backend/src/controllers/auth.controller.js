const otpService = require('../services/otp.service');
const emailService = require('../services/email.service');
const smsService = require('../services/sms.service');
const authService = require('../services/auth.service');
const googleService = require('../services/google.service');
const { successResponse, errorResponse } = require('../utils/response');

exports.requestOtp = async (req, res, next) => {
  try {
    const { identifier, type } = req.body;

    const otp = await otpService.createAndStoreOtp(identifier, type);

    if (type === 'email') {
      await emailService.sendEmail(identifier, otp);
    } else if (type === 'phone') {
      await smsService.sendSms(identifier, otp); // Prints to console
    }

    return successResponse(res, 'OTP sent successfully (Check console for SMS)', null);
  } catch (error) {
    next(error);
  }
};

exports.verifyOtp = async (req, res, next) => {
  try {
    const { identifier, type, otp, deviceId } = req.body;

    await otpService.verifyStoredOtp(identifier, otp);

    const userData = type === 'email'
      ? { email: identifier, emailVerified: true }
      : { phoneNumber: identifier, phoneVerified: true };

    const user = await authService.findOrCreateUser(userData);
    const tokens = await authService.createSessionAndTokens(user._id, deviceId);

    return successResponse(res, 'Authentication successful', { user, ...tokens });
  } catch (error) {
    if (['INVALID_OTP', 'OTP_EXPIRED_OR_INVALID', 'OTP_ATTEMPTS_EXCEEDED'].includes(error.message)) {
      return errorResponse(res, error.message, 400);
    }
    next(error);
  }
};

exports.googleAuth = async (req, res, next) => {
  try {
    const { idToken, deviceId } = req.body;

    // Verify token with Google
    const payload = await googleService.verifyGoogleToken(idToken);

    // Find or create user based on Google ID or Email
    const user = await authService.findOrCreateUser({
      googleId: payload.sub,
      email: payload.email,
      emailVerified: payload.email_verified,
    });

    // Create secure session
    const tokens = await authService.createSessionAndTokens(user._id, deviceId);

    return successResponse(res, 'Google Authentication successful', { user, ...tokens });
  } catch (error) {
    return errorResponse(res, 'Invalid Google Token', 401);
  }
};