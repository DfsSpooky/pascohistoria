import '../entities/timeline_event.dart';
import '../repositories/cultural_repository.dart';

class GetTimelineEvents {
  final CulturalRepository repository;

  GetTimelineEvents({required this.repository});

  Future<List<TimelineEvent>> call() {
    return repository.getTimelineEvents();
  }
}
