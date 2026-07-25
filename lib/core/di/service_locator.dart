import 'package:http/http.dart' as http;
import '../../features/dashboard/domain/repositories/cultural_repository.dart';
import '../../features/dashboard/domain/usecases/get_cultural_items.dart';
import '../../features/dashboard/domain/usecases/get_timeline_events.dart';
import '../../features/dashboard/data/datasources/remote_cultural_datasource.dart';
import '../../features/dashboard/data/repositories/cultural_repository_impl.dart';

class ServiceLocator {
  ServiceLocator._();
  
  static final _registry = <Type, Object>{};
  
  static void register<T extends Object>(T instance) {
    _registry[T] = instance;
  }
  
  static T get<T extends Object>() {
    final instance = _registry[T];
    if (instance == null) {
      throw Exception('Service of type $T not registered');
    }
    return instance as T;
  }
  
  static void init() {
    // 0. HTTP Client
    final httpClient = http.Client();
    register<http.Client>(httpClient);

    // 1. Data Sources
    const apiUrl = String.fromEnvironment(
      'API_URL',
      defaultValue: 'http://127.0.0.1:8000/api',
    );
    final remoteDataSource = RemoteCulturalDataSource(
      client: httpClient,
      baseUrl: apiUrl,
    );
    register<RemoteCulturalDataSource>(remoteDataSource);
    
    // 2. Repositories
    final culturalRepository = CulturalRepositoryImpl(dataSource: remoteDataSource);
    register<CulturalRepository>(culturalRepository);
    
    // 3. Use Cases
    register<GetCulturalItems>(GetCulturalItems(repository: culturalRepository));
    register<GetTimelineEvents>(GetTimelineEvents(repository: culturalRepository));
  }
}
