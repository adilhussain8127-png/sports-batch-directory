import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config/constants.dart';
import '../models/batch.dart';
import '../services/batch_service.dart';

/// Screen 2: form to create a new batch.
/// Returns `true` to the previous screen when a batch was created.
class AddBatchScreen extends StatefulWidget {
  const AddBatchScreen({super.key});

  @override
  State<AddBatchScreen> createState() => _AddBatchScreenState();
}

class _AddBatchScreenState extends State<AddBatchScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = BatchService();

  final _coachController = TextEditingController();
  final _feeController = TextEditingController();
  final _slotsController = TextEditingController();

  String? _sport;
  final Set<String> _selectedDays = {};
  bool _daysTouched = false; // only show the days error after a submit attempt
  bool _isSubmitting = false;

  @override
  void dispose() {
    _coachController.dispose();
    _feeController.dispose();
    _slotsController.dispose();
    super.dispose();
  }

  // ---------- Validators ----------

  String? _validateCoach(String? value) {
    if (value == null || value.trim().isEmpty) return 'Coach name is required';
    return null;
  }

  String? _validateSport(String? value) {
    if (value == null) return 'Please choose a sport';
    return null;
  }

  String? _validateFee(String? value) {
    if (value == null || value.trim().isEmpty) return 'Monthly fee is required';
    final fee = double.tryParse(value.trim());
    if (fee == null) return 'Enter a valid number';
    if (fee <= 0) return 'Fee must be greater than 0';
    return null;
  }

  String? _validateSlots(String? value) {
    if (value == null || value.trim().isEmpty) return 'Max slots is required';
    final slots = int.tryParse(value.trim());
    if (slots == null) return 'Enter a whole number';
    if (slots < 1) return 'Must be at least 1';
    return null;
  }

  bool get _daysValid => _selectedDays.isNotEmpty;

  // ---------- Submit ----------

  Future<void> _submit() async {
    setState(() => _daysTouched = true);

    final formValid = _formKey.currentState!.validate();
    if (!formValid || !_daysValid) return;

    setState(() => _isSubmitting = true);

    final fee = double.parse(_feeController.text.trim());
    final batch = Batch(
      id: '', // assigned by the server
      coachName: _coachController.text.trim(),
      sport: _sport!,
      monthlyFee: fee == fee.roundToDouble() ? fee.toInt() : fee,
      // keep Mon -> Sun order no matter which order they were tapped
      sessionDays: kWeekDays.where(_selectedDays.contains).toList(),
      maxSlots: int.parse(_slotsController.text.trim()),
      bookedSlots: 0,
    );

    try {
      await _service.createBatch(batch);
      if (!mounted) return;
      Navigator.of(context).pop(true); // back to Screen 1, which refreshes
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      setState(() => _isSubmitting = false);
    }
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Batch')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _coachController,
              decoration: const InputDecoration(
                labelText: 'Coach Name',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              validator: _validateCoach,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _sport,
              decoration: const InputDecoration(
                labelText: 'Sport',
                border: OutlineInputBorder(),
              ),
              items: kSports
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (value) => setState(() => _sport = value),
              validator: _validateSport,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _feeController,
              decoration: const InputDecoration(
                labelText: 'Monthly Fee (₹)',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
              textInputAction: TextInputAction.next,
              validator: _validateFee,
            ),
            const SizedBox(height: 16),
            Text('Session Days', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: kWeekDays
                  .map((day) => FilterChip(
                        label: Text(day),
                        selected: _selectedDays.contains(day),
                        onSelected: (selected) => setState(() {
                          selected ? _selectedDays.add(day) : _selectedDays.remove(day);
                        }),
                      ))
                  .toList(),
            ),
            if (_daysTouched && !_daysValid)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 12),
                child: Text(
                  'Select at least one day',
                  style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12),
                ),
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _slotsController,
              decoration: const InputDecoration(
                labelText: 'Max Slots',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: _validateSlots,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSubmitting ? null : _submit,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Create Batch'),
            ),
          ],
        ),
      ),
    );
  }
}
