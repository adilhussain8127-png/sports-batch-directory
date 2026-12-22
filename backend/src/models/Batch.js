const mongoose = require('mongoose');

const DAYS = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/**
 * A coaching batch, e.g. "Coach Rahul - Cricket - Rs 2000/month - Mon/Wed/Fri - 10 seats".
 * The rules here are a second line of defence; the request validator checks input first
 * and returns friendlier messages.
 */
const batchSchema = new mongoose.Schema(
  {
    coachName: {
      type: String,
      required: [true, 'coachName is required'],
      trim: true,
      minlength: [1, 'coachName cannot be empty'],
    },
    sport: {
      type: String,
      required: [true, 'sport is required'],
      trim: true,
    },
    monthlyFee: {
      type: Number,
      required: [true, 'monthlyFee is required'],
      min: [0.01, 'monthlyFee must be greater than 0'],
    },
    sessionDays: {
      type: [{ type: String, enum: DAYS }],
      validate: {
        validator: (days) => Array.isArray(days) && days.length >= 1,
        message: 'sessionDays must contain at least 1 day',
      },
    },
    maxSlots: {
      type: Number,
      required: [true, 'maxSlots is required'],
      min: [1, 'maxSlots must be at least 1'],
    },
    bookedSlots: {
      type: Number,
      default: 0,
      min: 0,
    },
  },
  { timestamps: true } // adds createdAt and updatedAt automatically
);

module.exports = mongoose.model('Batch', batchSchema);
module.exports.DAYS = DAYS;
