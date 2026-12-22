/// One coaching batch, matching the backend's Batch model.
class Batch {
  final String id;
  final String coachName;
  final String sport;
  final num monthlyFee;
  final List<String> sessionDays;
  final int maxSlots;
  final int bookedSlots;

  const Batch({
    required this.id,
    required this.coachName,
    required this.sport,
    required this.monthlyFee,
    required this.sessionDays,
    required this.maxSlots,
    required this.bookedSlots,
  });

  bool get isFull => bookedSlots >= maxSlots;

  /// e.g. "3 / 10 Filled"
  String get slotLabel => '$bookedSlots / $maxSlots Filled';

  /// Builds a Batch from the JSON the API returns.
  factory Batch.fromJson(Map<String, dynamic> json) {
    return Batch(
      id: json['_id'] as String,
      coachName: json['coachName'] as String,
      sport: json['sport'] as String,
      monthlyFee: json['monthlyFee'] as num,
      sessionDays: List<String>.from(json['sessionDays'] as List),
      maxSlots: (json['maxSlots'] as num).toInt(),
      bookedSlots: (json['bookedSlots'] as num? ?? 0).toInt(),
    );
  }

  /// JSON body for POST /api/batches (id and bookedSlots are set by the server).
  Map<String, dynamic> toCreateJson() {
    return {
      'coachName': coachName,
      'sport': sport,
      'monthlyFee': monthlyFee,
      'sessionDays': sessionDays,
      'maxSlots': maxSlots,
    };
  }
}
