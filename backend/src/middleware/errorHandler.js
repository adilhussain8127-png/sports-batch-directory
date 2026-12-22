/**
 * Unknown routes -> 404 JSON instead of Express's default HTML page.
 */
function notFound(req, res) {
  res.status(404).json({ message: `Route not found: ${req.method} ${req.originalUrl}` });
}

/**
 * Catches every error passed to next(err) and returns clean JSON.
 */
// eslint-disable-next-line no-unused-vars
function errorHandler(err, req, res, next) {
  // Body was not valid JSON
  if (err.type === 'entity.parse.failed') {
    return res.status(400).json({ message: 'Request body must be valid JSON' });
  }

  // Mongoose schema validation failed
  if (err.name === 'ValidationError') {
    const errors = Object.values(err.errors).map((e) => e.message);
    return res.status(400).json({ message: errors[0], errors });
  }

  // Malformed ObjectId or wrong type in a query
  if (err.name === 'CastError') {
    return res.status(400).json({ message: `Invalid value for ${err.path}` });
  }

  console.error(err);
  return res.status(500).json({ message: 'Something went wrong on the server' });
}

module.exports = { notFound, errorHandler };
