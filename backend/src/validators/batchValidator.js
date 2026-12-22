const { DAYS } = require('../models/Batch');

/**
 * Checks the body of POST /api/batches.
 * Returns { errors, value }: errors is a list of messages (empty when valid),
 * value is the cleaned-up batch ready to save.
 */
function validateCreateBatch(body = {}) {
  const errors = [];
  const { coachName, sport, monthlyFee, sessionDays, maxSlots } = body;

  // coachName: required, non-empty text
  if (typeof coachName !== 'string' || coachName.trim() === '') {
    errors.push('coachName is required and must be a non-empty string');
  }

  // sport: required, non-empty text
  if (typeof sport !== 'string' || sport.trim() === '') {
    errors.push('sport is required and must be a non-empty string');
  }

  // monthlyFee: required number greater than 0
  if (typeof monthlyFee !== 'number' || !Number.isFinite(monthlyFee) || monthlyFee <= 0) {
    errors.push('monthlyFee is required and must be a number greater than 0');
  }

  // sessionDays: required array with at least one valid day
  let cleanDays = [];
  if (!Array.isArray(sessionDays) || sessionDays.length === 0) {
    errors.push('sessionDays is required and must contain at least 1 day');
  } else {
    const invalid = sessionDays.filter((d) => !DAYS.includes(d));
    if (invalid.length > 0) {
      errors.push(`sessionDays has invalid values: ${invalid.join(', ')}. Use ${DAYS.join(', ')}`);
    }
    // remove duplicates and keep Mon -> Sun order
    cleanDays = DAYS.filter((d) => sessionDays.includes(d));
  }

  // maxSlots: required whole number, at least 1
  if (!Number.isInteger(maxSlots) || maxSlots < 1) {
    errors.push('maxSlots is required and must be a whole number of at least 1');
  }

  return {
    errors,
    value: {
      coachName: typeof coachName === 'string' ? coachName.trim() : coachName,
      sport: typeof sport === 'string' ? sport.trim() : sport,
      monthlyFee,
      sessionDays: cleanDays,
      maxSlots,
      // bookedSlots is always 0 for a new batch, even if the client sends something else
    },
  };
}

module.exports = { validateCreateBatch };
