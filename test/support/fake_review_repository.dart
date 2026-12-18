import 'package:cairn/features/review/data/review.dart';
import 'package:cairn/features/review/data/review_repository.dart';

/// An in-memory stand-in for the real repository, so tests never touch Supabase.
class FakeReviewRepository implements ReviewRepository {
  FakeReviewRepository({this.existing});

  Review? existing;
  int saves = 0;
  int? savedMood;
  String? savedNote;

  @override
  Future<Review?> reviewFor({
    required String roomId,
    required String userId,
    required DateTime day,
  }) async => existing;

  @override
  Future<void> save({
    required String roomId,
    required String userId,
    required DateTime day,
    required int? mood,
    required String note,
  }) async {
    saves++;
    savedMood = mood;
    savedNote = note;
    existing = Review(mood: mood, note: note);
  }
}
