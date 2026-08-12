const { z } = require('zod');

const requestOtpSchema = z.object({
  body: z.object({
    identifier: z.string().min(3),
    type: z.enum(['email', 'phone']),
  }),
});

const verifyOtpSchema = z.object({
  body: z.object({
    identifier: z.string().min(3),
    type: z.enum(['email', 'phone']),
    otp: z.string().length(6),
    deviceId: z.string().optional(),
  }),
});

const googleAuthSchema = z.object({
  body: z.object({
    idToken: z.string(),
    deviceId: z.string().optional(),
  }),
});

const validate = (schema) => (req, res, next) => {
  try {
    schema.parse({
      body: req.body,
      query: req.query,
      params: req.params,
    });
    next();
  } catch (err) {
    next(err);
  }
};

module.exports = {
  validate,
  requestOtpSchema,
  verifyOtpSchema,
  googleAuthSchema
};