const express = require('express');
const cors = require('cors');
const batchRoutes = require('./routes/batchRoutes');
const { notFound, errorHandler } = require('./middleware/errorHandler');

const app = express();

app.use(cors()); // allow requests from the Flutter app / browser
app.use(express.json()); // read JSON request bodies

// Simple health check: open http://localhost:5000/api/health in a browser
app.get('/api/health', (req, res) => res.json({ status: 'ok' }));

app.use('/api/batches', batchRoutes);

app.use(notFound);
app.use(errorHandler);

module.exports = app;
