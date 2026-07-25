import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../../core/di/service_locator.dart';
import '../../domain/entities/cultural_item.dart';
import '../../domain/entities/timeline_event.dart';
import '../../domain/usecases/get_cultural_items.dart';
import '../../domain/usecases/get_timeline_events.dart';

class DashboardNotifier extends ChangeNotifier {
  final GetCulturalItems _getCulturalItems = ServiceLocator.get<GetCulturalItems>();
  final GetTimelineEvents _getTimelineEvents = ServiceLocator.get<GetTimelineEvents>();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<CulturalItem> _dances = [];
  List<CulturalItem> get dances => _dances;

  List<CulturalItem> _legends = [];
  List<CulturalItem> get legends => _legends;

  List<CulturalItem> _customs = [];
  List<CulturalItem> get customs => _customs;

  List<TimelineEvent> _timelineEvents = [];
  List<TimelineEvent> get timelineEvents => _timelineEvents;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  int _currentMenuIndex = 0;
  int get currentMenuIndex => _currentMenuIndex;

  CulturalItem? _selectedItem;
  CulturalItem? get selectedItem => _selectedItem;

  // Background Music State
  late final AudioPlayer _bgMusicPlayer;
  bool _isBgMusicPlaying = false;
  bool get isBgMusicPlaying => _isBgMusicPlaying;

  DashboardNotifier() {
    _bgMusicPlayer = AudioPlayer();
    _bgMusicPlayer.setReleaseMode(ReleaseMode.loop);
    _bgMusicPlayer.setVolume(0.12); // Keep background music very soft
    loadAllData();
  }

  void selectTab(int index) {
    _currentMenuIndex = index;
    notifyListeners();
  }

  void selectItem(CulturalItem? item) {
    _selectedItem = item;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _filterItemsLocally();
  }

  Future<void> toggleBgMusic() async {
    try {
      if (_isBgMusicPlaying) {
        await _bgMusicPlayer.pause();
        _isBgMusicPlaying = false;
      } else {
        // Soft traditional instrumental loop track
        await _bgMusicPlayer.play(UrlSource('https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3'));
        _isBgMusicPlaying = true;
      }
      notifyListeners();
    } catch (_) {
      // Fail silently to avoid breaking page visual state
    }
  }

  @override
  void dispose() {
    _bgMusicPlayer.dispose();
    super.dispose();
  }

  // Caches loaded items for filtering
  List<CulturalItem> _allDances = [];
  List<CulturalItem> _allLegends = [];
  List<CulturalItem> _allCustoms = [];

  Future<void> loadAllData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1. Fetch items
      _allDances = await _getCulturalItems(type: CulturalItemType.dance);
      _allLegends = await _getCulturalItems(type: CulturalItemType.legend);
      _allCustoms = await _getCulturalItems(type: CulturalItemType.custom);

      // 2. Fetch timeline events
      _timelineEvents = await _getTimelineEvents();

      // Apply initial filters
      _filterItemsLocally();
    } catch (e) {
      _errorMessage = 'Error al cargar los datos culturales: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _filterItemsLocally() {
    if (_searchQuery.isEmpty) {
      _dances = List.from(_allDances);
      _legends = List.from(_allLegends);
      _customs = List.from(_allCustoms);
    } else {
      final query = _searchQuery.toLowerCase();
      
      bool matches(CulturalItem item) {
        return item.title.toLowerCase().contains(query) ||
            item.subtitle.toLowerCase().contains(query) ||
            item.description.toLowerCase().contains(query) ||
            item.location.toLowerCase().contains(query);
      }

      _dances = _allDances.where(matches).toList();
      _legends = _allLegends.where(matches).toList();
      _customs = _allCustoms.where(matches).toList();
    }
    notifyListeners();
  }

  // Notifications State
  List<NotificationItem> _notifications = [
    NotificationItem(
      id: 'notif_1',
      title: 'Nueva Leyenda Disponible',
      message: 'Se ha añadido "La Gringa de la Laguna" a la mitología pasqueña. ¡Ven a leer este misterioso relato!',
      timestamp: 'Hace 5 min',
      icon: '📖',
    ),
    NotificationItem(
      id: 'notif_2',
      title: 'Trivia de la Semana',
      message: 'Demuestra tus conocimientos respondiendo el cuestionario sobre danzas tradicionales.',
      timestamp: 'Hace 1 hora',
      icon: '💡',
    ),
    NotificationItem(
      id: 'notif_3',
      title: 'Nuevo Hito Histórico',
      message: 'Se incorporó "La Fundación de Cerro de Pasco" al mapa interactivo.',
      timestamp: 'Hace 2 horas',
      icon: '🗺️',
    ),
  ];
  List<NotificationItem> get notifications => _notifications.where((n) => !n.isRead).toList();

  int get unreadNotificationsCount => _notifications.where((n) => !n.isRead).length;

  void markNotificationAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
    }
  }

  void markAllNotificationsAsRead() {
    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
  }
}

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final String timestamp;
  final bool isRead;
  final String icon;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    this.isRead = false,
    required this.icon,
  });

  NotificationItem copyWith({
    String? id,
    String? title,
    String? message,
    String? timestamp,
    bool? isRead,
    String? icon,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      icon: icon ?? this.icon,
    );
  }
}
