/// The five mood choices on the Review screen, from 1 (rough) to 5 (great).
const moodLabels = ['Rough', 'Meh', 'Okay', 'Good', 'Great'];

final class Review {
  const Review({required this.mood, required this.note});

  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(mood: map['mood'] as int?, note: map['note'] as String);
  }

  /// 1 (rough) to 5 (great), or null when not chosen.
  final int? mood;
  final String note;
}
