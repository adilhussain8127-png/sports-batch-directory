/**
 * Optional: fills the database with a few sample batches.
 * Run with: npm run seed
 * Warning: deletes existing batches first.
 */
require('dotenv').config();

const mongoose = require('mongoose');
const Batch = require('../models/Batch');

const samples = [
  { coachName: 'Rahul Sharma', sport: 'Cricket', monthlyFee: 2000, sessionDays: ['Mon', 'Wed', 'Fri'], maxSlots: 10, bookedSlots: 3 },
  { coachName: 'Priya Nair', sport: 'Badminton', monthlyFee: 1500, sessionDays: ['Tue', 'Thu'], maxSlots: 8, bookedSlots: 7 },
  { coachName: 'Arjun Mehta', sport: 'Football', monthlyFee: 1800, sessionDays: ['Sat', 'Sun'], maxSlots: 20, bookedSlots: 5 },
  { coachName: 'Imran Khan', sport: 'Cricket', monthlyFee: 2500, sessionDays: ['Tue', 'Thu', 'Sat'], maxSlots: 2, bookedSlots: 0 },
];

async function seed() {
  await mongoose.connect(process.env.MONGODB_URI);
  await Batch.deleteMany({});
  await Batch.insertMany(samples);
  console.log(`Inserted ${samples.length} sample batches`);
  await mongoose.disconnect();
}

seed().catch((err) => {
  console.error('Seeding failed:', err.message);
  process.exit(1);
});
