const { errorResponse } = require('../utils/response');

module.exports = (err, req, res, next) => {
  console.error('[Error Middleware]:', err);

  if (err.name === 'ZodError') {
    return errorResponse(res, 'Validation Error', 400, err.errors);
  }

  return errorResponse(res, 'Internal Server Error', 500);
};