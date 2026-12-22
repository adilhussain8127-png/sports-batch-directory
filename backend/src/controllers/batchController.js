const mongoose = require('mongoose');
const Batch = require('../models/Batch');
const { validateCreateBatch } = require('../validators/batchValidator');

// Escapes special regex characters so user input is treated as plain text.
const escapeRegex = (text) => text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

/**
 * POST /api/batches
 * Creates a new batch after validating the input.
 */
async function createBatch(req, res, next) {
  try {
    const { errors, value } = validateCreateBatch(req.body);

    if (errors.length > 0) {
      return res.status(400).json({ message: errors[0], errors });
    }

    const batch = await Batch.create(value);
    return res.status(201).json({ message: 'Batch created', data: batch });
  } catch (err) {
    return next(err);
  }
}

/**
 * GET /api/batches?sport=Cricket
 * Returns all batches, newest first. If ?sport= is given, returns only that sport
 * (case-insensitive, so "cricket" also matches "Cricket").
 */
async function getBatches(req, res, next) {
  try {
    const filter = {};
    const sport = typeof req.query.sport === 'string' ? req.query.sport.trim() : '';

    if (sport && sport.toLowerCase() !== 'all') {
      filter.sport = { $regex: `^${escapeRegex(sport)}$`, $options: 'i' };
    }

    const batches = await Batch.find(filter).sort({ createdAt: -1 });
    return res.json({ count: batches.length, data: batches });
  } catch (err) {
    return next(err);
  }
}

/**
 * PATCH /api/batches/:id/book
 * Books one seat.
 *
 * The check ("is there a free seat?") and the update (+1) happen in ONE database
 * operation, so two people booking the last seat at the same moment can never
 * push bookedSlots above maxSlots.
 */
async function bookSeat(req, res, next) {
  try {
    const { id } = req.params;

    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: 'Invalid batch id' });
    }

    const updated = await Batch.findOneAndUpdate(
      { _id: id, $expr: { $lt: ['$bookedSlots', '$maxSlots'] } }, // only if a seat is free
      { $inc: { bookedSlots: 1 } },
      { returnDocument: 'after' } // return the batch after the update
    );

    if (updated) {
      return res.json({ message: 'Seat booked', data: updated });
    }

    // Nothing was updated: either the batch doesn't exist, or it's full.
    const exists = await Batch.exists({ _id: id });
    if (!exists) {
      return res.status(404).json({ message: 'Batch not found' });
    }
    return res.status(400).json({ message: 'Batch is full' });
  } catch (err) {
    return next(err);
  }
}

module.exports = { createBatch, getBatches, bookSeat };
