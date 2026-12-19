import '../../features/categories/data/repositories/category_repository.dart';
import '../../features/experiences/data/repositories/experience_repository.dart';
import '../../features/reviews/data/repositories/review_repository.dart';
import '../../features/sessions/data/repositories/session_repository.dart';

class CacheSeedService {
  final CategoryRepository _categories;
  final ExperienceRepository _experiences;
  final SessionRepository _sessions;
  final ReviewRepository _reviews;

  CacheSeedService({
    required CategoryRepository categories,
    required ExperienceRepository experiences,
    required SessionRepository sessions,
    required ReviewRepository reviews,
  })  : _categories = categories,
        _experiences = experiences,
        _sessions = sessions,
        _reviews = reviews;

  Future<void> seed() async {
    await _categories.refreshFromServer();
    await _experiences.refreshFromServer();
    await _sessions.refreshFromServer();
    await _reviews.refreshAllFromServer();
  }
}