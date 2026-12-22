const express = require('express');
const { createBatch, getBatches, bookSeat } = require('../controllers/batchController');

const router = express.Router();

router.post('/', createBatch); // POST  /api/batches
router.get('/', getBatches); // GET   /api/batches?sport=Cricket
router.patch('/:id/book', bookSeat); // PATCH /api/batches/:id/book

module.exports = router;
