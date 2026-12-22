import 'package:flutter/material.dart';

import '../models/batch.dart';

/// One batch in the list: coach, sport, fee, days, slots and a Book Seat button.
class BatchCard extends StatelessWidget {
  final Batch batch;
  final bool isBooking;
  final VoidCallback onBook;

  const BatchCard({
    super.key,
    required this.batch,
    required this.isBooking,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(batch.coachName, style: theme.textTheme.titleMedium),
                ),
                Chip(
                  label: Text(batch.sport),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 6),
            _InfoRow(icon: Icons.currency_rupee, text: '${_formatFee(batch.monthlyFee)} / month'),
            _InfoRow(icon: Icons.calendar_today, text: batch.sessionDays.join(', ')),
            _InfoRow(icon: Icons.people, text: batch.slotLabel),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                // null onPressed = disabled button
                onPressed: (batch.isFull || isBooking) ? null : onBook,
                child: isBooking
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(batch.isFull ? 'Full' : 'Book Seat'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 2000 -> "2000", 1499.5 -> "1499.50"
  static String _formatFee(num fee) =>
      fee == fee.roundToDouble() ? fee.toInt().toString() : fee.toStringAsFixed(2);
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 6),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
