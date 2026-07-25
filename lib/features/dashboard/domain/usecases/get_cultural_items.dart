import '../entities/cultural_item.dart';
import '../repositories/cultural_repository.dart';

class GetCulturalItems {
  final CulturalRepository repository;

  GetCulturalItems({required this.repository});

  Future<List<CulturalItem>> call({CulturalItemType? type, String? query}) {
    return repository.getCulturalItems(type: type, query: query);
  }
}
