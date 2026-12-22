import 'package:flutter_test/flutter_test.dart';
import 'package:sports_batch_directory/models/batch.dart';

void main() {
  test('Batch.fromJson reads API data and computes slot label', () {
    final batch = Batch.fromJson({
      '_id': 'abc123',
      'coachName': 'Rahul',
      'sport': 'Cricket',
      'monthlyFee': 2000,
      'sessionDays': ['Mon', 'Wed'],
      'maxSlots': 10,
      'bookedSlots': 3,
    });

    expect(batch.id, 'abc123');
    expect(batch.slotLabel, '3 / 10 Filled');
    expect(batch.isFull, isFalse);
  });

  test('Batch is full when bookedSlots reaches maxSlots', () {
    final batch = Batch.fromJson({
      '_id': 'x',
      'coachName': 'Priya',
      'sport': 'Badminton',
      'monthlyFee': 1500,
      'sessionDays': ['Tue'],
      'maxSlots': 2,
      'bookedSlots': 2,
    });

    expect(batch.isFull, isTrue);
  });
}
