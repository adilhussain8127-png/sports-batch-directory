import 'package:flutter/material.dart';

import '../config/constants.dart';
import '../models/batch.dart';
import '../services/batch_service.dart';
import '../widgets/batch_card.dart';
import 'add_batch_screen.dart';

/// Screen 1: lists batches, filters by sport, books seats.
class BatchListScreen extends StatefulWidget {
  const BatchListScreen({super.key});

  @override
  State<BatchListScreen> createState() => _BatchListScreenState();
}

class _BatchListScreenState extends State<BatchListScreen> {
  final BatchService _service = BatchService();

  List<Batch> _batches = [];
  bool _isLoading = true;
  String? _error;
  String _selectedSport = 'All';
  final Set<String> _bookingIds = {}; // batches with a booking in progress

  @override
  void initState() {
    super.initState();
    _loadBatches();
  }

  /// Fetches batches from the backend, using the selected sport as a filter.
  Future<void> _loadBatches() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final batches = await _service.fetchBatches(sport: _selectedSport);
      if (!mounted) return;
      setState(() => _batches = batches);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onSportSelected(String sport) {
    if (sport == _selectedSport) return;
    setState(() => _selectedSport = sport);
    _loadBatches(); // the backend does the filtering
  }

  /// Books one seat and swaps in the updated batch returned by the server.
  Future<void> _bookSeat(Batch batch) async {
    setState(() => _bookingIds.add(batch.id));

    try {
      final updated = await _service.bookSeat(batch.id);
      if (!mounted) return;
      setState(() {
        final index = _batches.indexWhere((b) => b.id == updated.id);
        if (index != -1) _batches[index] = updated;
      });
      _showMessage('Seat booked with ${updated.coachName}');
    } catch (e) {
      if (!mounted) return;
      _showMessage(e.toString());
      // e.g. "Batch is full" because someone else took the last seat: refresh the list
      _loadBatches();
    } finally {
      if (mounted) setState(() => _bookingIds.remove(batch.id));
    }
  }

  /// Opens Screen 2. If a batch was created, refreshes the list.
  Future<void> _openAddBatch() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AddBatchScreen()),
    );

    if (created == true && mounted) {
      _showMessage('Batch created');
      _loadBatches();
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sports Batches')),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddBatch,
        tooltip: 'Add batch',
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          _buildSportFilter(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildSportFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: kSportFilters
            .map((sport) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(sport),
                    selected: _selectedSport == sport,
                    onSelected: (_) => _onSportSelected(sport),
                  ),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return _ErrorView(message: _error!, onRetry: _loadBatches);
    }

    if (_batches.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadBatches,
        child: ListView(
          children: [
            const SizedBox(height: 120),
            Center(
              child: Text(
                _selectedSport == 'All'
                    ? 'No batches yet.\nTap + to add one.'
                    : 'No $_selectedSport batches yet.',
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBatches,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 88), // room for the + button
        itemCount: _batches.length,
        itemBuilder: (context, index) {
          final batch = _batches[index];
          return BatchCard(
            batch: batch,
            isBooking: _bookingIds.contains(batch.id),
            onBook: () => _bookSeat(batch),
          );
        },
      ),
    );
  }
}

/// Shown when the server is offline or unreachable.
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 56, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
