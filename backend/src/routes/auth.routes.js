const express = require('express');
const router = express.Router();
const authController = require('../controllers/auth.controller');
const { validate, requestOtpSchema, verifyOtpSchema, googleAuthSchema } = require('../middleware/validation.middleware');

router.post('/request-otp', validate(requestOtpSchema), authController.requestOtp);
router.post('/verify-otp', validate(verifyOtpSchema), authController.verifyOtp);
router.post('/google', validate(googleAuthSchema), authController.googleAuth);

module.exports = router;