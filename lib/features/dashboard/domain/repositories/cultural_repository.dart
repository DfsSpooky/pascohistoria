import '../entities/cultural_item.dart';
import '../entities/timeline_event.dart';

abstract class CulturalRepository {
  Future<List<CulturalItem>> getCulturalItems({CulturalItemType? type, String? query});
  Future<List<TimelineEvent>> getTimelineEvents();
}
