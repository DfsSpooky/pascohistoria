import '../../domain/entities/cultural_item.dart';
import '../../domain/entities/timeline_event.dart';
import '../../domain/repositories/cultural_repository.dart';
import '../datasources/remote_cultural_datasource.dart';

class CulturalRepositoryImpl implements CulturalRepository {
  final RemoteCulturalDataSource dataSource;

  CulturalRepositoryImpl({required this.dataSource});

  @override
  Future<List<CulturalItem>> getCulturalItems({
    CulturalItemType? type,
    String? query,
  }) async {
    final items = await dataSource.getCulturalItems();
    
    return items.where((item) {
      final matchesType = type == null || item.type == type;
      final matchesQuery = query == null ||
          query.isEmpty ||
          item.title.toLowerCase().contains(query.toLowerCase()) ||
          item.subtitle.toLowerCase().contains(query.toLowerCase()) ||
          item.description.toLowerCase().contains(query.toLowerCase());
      return matchesType && matchesQuery;
    }).toList();
  }

  @override
  Future<List<TimelineEvent>> getTimelineEvents() async {
    return dataSource.getTimelineEvents();
  }
}
