import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/cultural_item.dart';
import '../pages/cultural_detail_page.dart';
import '../../../../core/di/service_locator.dart';
import '../state/dashboard_notifier.dart';

class InteractiveMap extends StatefulWidget {
  final List<CulturalItem> culturalItems;

  const InteractiveMap({
    super.key,
    required this.culturalItems,
  });

  @override
  State<InteractiveMap> createState() => _InteractiveMapState();
}

class _InteractiveMapState extends State<InteractiveMap> {
  MapPoint? _selectedPoint;
  final MapController _mapController = MapController();
  
  LatLng? _userLocation;
  double? _userAltitude;
  bool _isLoadingLocation = false;
  String? _locationError;
  
  String _selectedFilter = 'Todos';

  List<MapPoint> get _filteredPoints {
    final all = _allPoints;
    if (_selectedFilter == 'Todos') {
      return all;
    }
    if (_selectedFilter == 'Puntos Históricos') {
      return all.where((p) => p.culturalItem == null).toList();
    }
    return all.where((p) => p.landmarkType == _selectedFilter).toList();
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    String displayLabel = label;
    if (label == 'Puntos Históricos') displayLabel = 'Municipales';
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = label;
          _selectedPoint = null; // Clear selected point when filter changes
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.tealPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          displayLabel,
          style: TextStyle(
            color: isSelected
                ? AppColors.white
                : (Theme.of(context).brightness == Brightness.dark
                    ? AppColors.white.withValues(alpha: 0.7)
                    : AppColors.lightTextSecondary),
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  final List<MapPoint> _staticPoints = [
    MapPoint(
      name: 'Plaza Carrión (Chaupimarca)',
      description: 'La histórica plaza principal de Chaupimarca, dedicada a Daniel Alcides Carrión, el héroe nacional de la medicina peruana nacido aquí. Alrededor se aprecian las casonas de estilo colonial y republicano.',
      altitude: '4,338 m.s.n.m.',
      coordinates: const LatLng(-10.6865, -76.2575),
      landmarkType: 'Plaza Histórica',
    ),
    MapPoint(
      name: 'Laguna de Patarcocha',
      description: 'Cuerpo de agua natural situado en el centro de la ciudad de Cerro de Pasco. Protagonista de ricas leyendas y cuentos urbanos, representa una parte fundamental de la identidad geográfica urbana.',
      altitude: '4,330 m.s.n.m.',
      coordinates: const LatLng(-10.6820, -76.2515),
      landmarkType: 'Laguna Urbana',
    ),
    MapPoint(
      name: 'Tajo Abierto Raúl Rojas',
      description: 'El gigantesco cráter minero a tajo abierto situado en el centro geográfico de la ciudad. Es una de las explotaciones mineras a cielo abierto más altas y representativas del mundo entero.',
      altitude: '4,350 m.s.n.m.',
      coordinates: const LatLng(-10.6800, -76.2620),
      landmarkType: 'Tajo Minero',
    ),
  ];

  List<MapPoint> get _allPoints {
    final pointsList = List<MapPoint>.from(_staticPoints);
    for (final item in widget.culturalItems) {
      if (item.latitude != null && item.longitude != null) {
        // Avoid duplicate coordinates
        final exists = pointsList.any((p) => 
          (p.coordinates.latitude - item.latitude!).abs() < 0.0001 &&
          (p.coordinates.longitude - item.longitude!).abs() < 0.0001
        );
        if (!exists) {
          pointsList.add(
            MapPoint(
              name: item.title,
              description: item.description,
              altitude: item.id == 'custom_huayllay' ? '4,310 m.s.n.m.' : '4,338 m.s.n.m.',
              coordinates: LatLng(item.latitude!, item.longitude!),
              landmarkType: item.category,
              culturalItem: item,
            ),
          );
        }
      }
    }
    return pointsList;
  }

  Future<double?> _fetchAltitudeFromApi(double lat, double lng) async {
    try {
      final url = Uri.parse('https://api.open-meteo.com/v1/elevation?latitude=$lat&longitude=$lng');
      final response = await http.get(url).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['elevation'] != null && data['elevation'] is List && data['elevation'].isNotEmpty) {
          return (data['elevation'][0] as num).toDouble();
        }
      }
    } catch (_) {
      // Fallback silently if API lookup fails
    }
    return null;
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
      _locationError = null;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw 'Los servicios de ubicación están desactivados. Por favor, actívalos.';
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw 'Permiso de ubicación denegado.';
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        throw 'Ubicación denegada permanentemente en los ajustes.';
      }

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final latLng = LatLng(position.latitude, position.longitude);
      double? altitude = position.altitude;
      
      // If GPS sensor returned 0 (common in web environments), fetch from elevation API
      if (altitude == 0.0) {
        final apiAltitude = await _fetchAltitudeFromApi(position.latitude, position.longitude);
        if (apiAltitude != null) {
          altitude = apiAltitude;
        }
      }

      setState(() {
        _userLocation = latLng;
        _userAltitude = altitude;
        _isLoadingLocation = false;
        
        _selectedPoint = MapPoint(
          name: 'Tu Ubicación Actual',
          description: 'Ubicación obtenida a través del GPS de tu dispositivo. Tu latitud es ${latLng.latitude.toStringAsFixed(4)} y tu longitud es ${latLng.longitude.toStringAsFixed(4)}.',
          altitude: altitude != null ? '${altitude.toStringAsFixed(1)} m.s.n.m.' : 'No disponible',
          coordinates: latLng,
          landmarkType: 'Mi GPS',
        );
      });

      // Animate camera to focus on current user coordinates
      _mapController.move(latLng, 15.0);
    } catch (e) {
      setState(() {
        _isLoadingLocation = false;
        _locationError = e.toString();
        
        _selectedPoint = MapPoint(
          name: 'Error de Ubicación',
          description: 'No se pudo obtener la ubicación GPS: $e',
          altitude: 'Desconocido',
          coordinates: const LatLng(-10.6835, -76.2560),
          landmarkType: 'Error',
        );
      });
    }
  }

  void _onPointSelected(MapPoint point) {
    setState(() {
      _selectedPoint = point;
    });
    _mapController.move(point.coordinates, 15.5);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 520,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).dividerColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 750;

            final mapWidget = Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: const LatLng(-10.6835, -76.2560), // Focuses on Cerro de Pasco city centre
                    initialZoom: 14.2,
                    maxZoom: 18.0,
                    minZoom: 2.0,
                  ),
                  children: [
                    // OpenStreetMap Tile Layer
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.pascohistoria.app',
                    ),
                    
                    // Landmark Markers Layer
                    MarkerLayer(
                      markers: [
                        ..._filteredPoints.map((point) {
                          final isSelected = _selectedPoint?.coordinates == point.coordinates;
                          return Marker(
                            point: point.coordinates,
                            width: 45,
                            height: 45,
                            child: _MapPin(
                              isSelected: isSelected,
                              onTap: () => _onPointSelected(point),
                            ),
                          );
                        }),
                        
                        // If user location is fetched successfully, show a blue radar marker
                        if (_userLocation != null)
                          Marker(
                            point: _userLocation!,
                            width: 48,
                            height: 48,
                            child: _UserLocationPin(
                              onTap: () {
                                setState(() {
                                  _selectedPoint = MapPoint(
                                    name: 'Tu Ubicación Actual',
                                    description: 'Ubicación obtenida a través de tu navegador/dispositivo. Estás en tiempo real sobre el mapa.',
                                    altitude: _userAltitude != null ? '${_userAltitude!.toStringAsFixed(1)} m.s.n.m.' : 'No disponible',
                                    coordinates: _userLocation!,
                                    landmarkType: 'Mi GPS',
                                  );
                                });
                                _mapController.move(_userLocation!, 15.0);
                              },
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                
                // Locate Me FAB overlay
                Positioned(
                  bottom: 16,
                  right: 16,
                  child: FloatingActionButton(
                    heroTag: 'locate_me_fab',
                    mini: true,
                    elevation: 4,
                    backgroundColor: AppColors.tealPrimary,
                    foregroundColor: AppColors.white,
                    onPressed: _isLoadingLocation ? null : _getCurrentLocation,
                    tooltip: 'Buscar mi ubicación',
                    child: _isLoadingLocation
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: AppColors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.my_location_rounded, size: 20),
                  ),
                ),

                // Layer filters chip Row overlay
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Theme.of(context).dividerColor),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x08000000),
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        )
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildFilterChip('Todos'),
                        const SizedBox(width: 4),
                        _buildFilterChip('Danza'),
                        const SizedBox(width: 4),
                        _buildFilterChip('Leyenda'),
                        const SizedBox(width: 4),
                        _buildFilterChip('Costumbre'),
                        const SizedBox(width: 4),
                        _buildFilterChip('Puntos Históricos'),
                      ],
                    ),
                  ),
                ),
              ],
            );

            final sidebarWidget = Container(
              width: isCompact ? double.infinity : 320,
              height: isCompact ? 190 : double.infinity,
              decoration: BoxDecoration(
                color: AppColors.slateDark.withValues(alpha: 0.96),
                border: Border(
                  left: isCompact ? BorderSide.none : const BorderSide(color: Color(0xFF1E3A37), width: 1.5),
                  top: isCompact ? const BorderSide(color: Color(0xFF1E3A37), width: 1.5) : BorderSide.none,
                ),
              ),
              child: _selectedPoint != null
                  ? _MapInfoPanel(
                      point: _selectedPoint!,
                      onClose: () => setState(() => _selectedPoint = null),
                      isError: _selectedPoint!.landmarkType == 'Error',
                    )
                  : _MapInstructionsPlaceholder(
                      onLocatePressed: _getCurrentLocation,
                      isLoading: _isLoadingLocation,
                      errorMessage: _locationError,
                    ),
            );

            return isCompact
                ? Column(
                    children: [
                      Expanded(child: mapWidget),
                      sidebarWidget,
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: mapWidget),
                      sidebarWidget,
                    ],
                  );
          },
        ),
      ),
    );
  }
}

class MapPoint {
  final String name;
  final String description;
  final String altitude;
  final LatLng coordinates;
  final String landmarkType;
  final CulturalItem? culturalItem;

  MapPoint({
    required this.name,
    required this.description,
    required this.altitude,
    required this.coordinates,
    required this.landmarkType,
    this.culturalItem,
  });
}

class _MapPin extends StatefulWidget {
  final bool isSelected;
  final VoidCallback onTap;

  const _MapPin({
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_MapPin> createState() => _MapPinState();
}

class _MapPinState extends State<_MapPin> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = widget.isSelected ? AppColors.goldBright : AppColors.tealPrimary;
    
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isHovered || widget.isSelected ? 1.2 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Pulse waves
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: activeColor.withValues(alpha: 0.5 - (_controller.value * 0.4)),
                        width: 1 + (_controller.value * 5),
                      ),
                    ),
                  );
                },
              ),
              
              // Pin Core
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: activeColor,
                    width: 3.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.4),
                      blurRadius: 6,
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserLocationPin extends StatefulWidget {
  final VoidCallback onTap;

  const _UserLocationPin({required this.onTap});

  @override
  State<_UserLocationPin> createState() => _UserLocationPinState();
}

class _UserLocationPinState extends State<_UserLocationPin> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const userColor = Colors.blueAccent;
    
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Wave pulse
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: userColor.withValues(alpha: 0.6 * (1.0 - _controller.value)),
                      width: 1.0 + (_controller.value * 6),
                    ),
                  ),
                );
              },
            ),
            
            // Outer glow
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: userColor.withValues(alpha: 0.2),
                border: Border.all(color: userColor.withValues(alpha: 0.4), width: 1.5),
              ),
            ),
            
            // Solid center
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: userColor,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapInfoPanel extends StatelessWidget {
  final MapPoint point;
  final VoidCallback onClose;
  final bool isError;

  const _MapInfoPanel({
    required this.point,
    required this.onClose,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    final badgeColor = isError ? Colors.redAccent : AppColors.goldBright;
    
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: badgeColor.withValues(alpha: 0.4)),
                ),
                child: Text(
                  point.landmarkType.toUpperCase(),
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: badgeColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, color: AppColors.white, size: 18),
                onPressed: onClose,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            point.name,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 10),
          if (!isError)
            Row(
              children: [
                const Icon(Icons.landscape_rounded, color: AppColors.goldBright, size: 14),
                const SizedBox(width: 6),
                Text(
                  'Altitud: ${point.altitude}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.tealLight,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFF1E3A37)),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                point.description,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.white.withValues(alpha: 0.85),
                  height: 1.5,
                ),
              ),
            ),
          ),
          if (point.culturalItem != null) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  final isWide = MediaQuery.of(context).size.width > 950;
                  if (isWide && point.culturalItem != null) {
                    try {
                      ServiceLocator.get<DashboardNotifier>().selectItem(point.culturalItem!);
                      return;
                    } catch (_) {}
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CulturalDetailPage(item: point.culturalItem!),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.tealPrimary,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: const Text(
                  'Ver Detalles',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MapInstructionsPlaceholder extends StatelessWidget {
  final VoidCallback onLocatePressed;
  final bool isLoading;
  final String? errorMessage;

  const _MapInstructionsPlaceholder({
    required this.onLocatePressed,
    required this.isLoading,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.map_rounded, color: AppColors.goldBright, size: 36),
          const SizedBox(height: 16),
          const Text(
            'Exploración Geográfica',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Consulta los hitos de la ciudad o encuentra tu ubicación en tiempo real para conocer tu altitud exacta en metros.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.tealLight,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          
          if (errorMessage != null) ...[
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.redAccent,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 8),
          ],

          ElevatedButton.icon(
            onPressed: isLoading ? null : onLocatePressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.tealPrimary,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            icon: isLoading
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      color: AppColors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.gps_fixed_rounded, size: 14),
            label: const Text(
              'Encontrar mi altitud',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
