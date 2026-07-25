import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../state/dashboard_notifier.dart';
import '../../../../core/di/service_locator.dart';
import '../widgets/navigation_sidebar.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/history_timeline.dart';
import '../widgets/customs_grid.dart';
import '../widgets/full_gallery_grid.dart';
import '../widgets/interactive_map.dart';
import 'cultural_detail_page.dart';
import '../widgets/trivia_challenge.dart';
import '../widgets/netflix_billboard.dart';
import '../widgets/media_category_row.dart';

class CerroCulturalDashboard extends StatefulWidget {
  const CerroCulturalDashboard({super.key});

  @override
  State<CerroCulturalDashboard> createState() => _CerroCulturalDashboardState();
}

class _CerroCulturalDashboardState extends State<CerroCulturalDashboard> {
  late final DashboardNotifier _notifier;

  @override
  void initState() {
    super.initState();
    // Initialize state notifier
    _notifier = DashboardNotifier();
    ServiceLocator.register<DashboardNotifier>(_notifier);
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _notifier,
      builder: (context, child) {
        final hasSelectedItem = _notifier.selectedItem != null;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: Stack(
            children: [
              // Main Layout Frame
              Row(
                children: [
                  // Left Navigation Sidebar
                  NavigationSidebar(
                    selectedIndex: _notifier.currentMenuIndex,
                    onItemSelected: (index) {
                      _notifier.selectItem(null); // Clear selected details on tab switch
                      _notifier.selectTab(index);
                    },
                  ),
                  
                  // Right Main Content Panel
                  Expanded(
                    child: SafeArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header with search triggers
                          Padding(
                            padding: const EdgeInsets.only(left: 40, right: 40, top: 32),
                            child: DashboardHeader(
                              searchQuery: _notifier.searchQuery,
                              onSearchChanged: _notifier.setSearchQuery,
                            ),
                          ),
                          
                          // Scrollable content viewport
                          Expanded(
                            child: _buildBodyContent(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // Premium Modal Overlay Dialog (displays if an item is selected)
              if (hasSelectedItem)
                _buildPremiumModalOverlay(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPremiumModalOverlay(BuildContext context) {
    final item = _notifier.selectedItem!;
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isCompact = screenWidth < 700;

    return Positioned.fill(
      child: Stack(
        children: [
          // 1. Backdrop blur barrier (clicking it closes the modal)
          Positioned.fill(
            child: GestureDetector(
              onTap: () => _notifier.selectItem(null),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.7),
                ),
              ),
            ),
          ),
          
          // 2. Animated Modal Content Centerer
          Center(
            child: Container(
              margin: const EdgeInsets.all(24),
              width: isCompact ? double.infinity : 900,
              height: isCompact ? screenHeight * 0.85 : 620,
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Theme.of(context).dividerColor, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.6),
                    blurRadius: 40,
                    offset: const Offset(0, 15),
                  )
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  children: [
                    // The detail page content
                    CulturalDetailPage(item: item),
                    
                    // Floating close button at top right
                    Positioned(
                      top: 16,
                      right: 16,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.close_rounded, color: AppColors.white, size: 20),
                          onPressed: () => _notifier.selectItem(null),
                          tooltip: 'Cerrar detalles',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyContent() {
    if (_notifier.isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppColors.tealPrimary),
            SizedBox(height: 16),
            Text(
              'Cargando tesoros históricos...',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    if (_notifier.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, color: AppColors.goldAccent, size: 48),
            const SizedBox(height: 16),
            Text(
              _notifier.errorMessage!,
              style: const TextStyle(color: AppColors.slateDark, fontSize: 15),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _notifier.loadAllData,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    // Determine viewport content based on the active sidebar menu index
    final int index = _notifier.currentMenuIndex;

    switch (index) {
      case 0:
        // Inicio (Main Home View)
        return SingleChildScrollView(
          padding: const EdgeInsets.only(left: 40, right: 40, bottom: 32),
          child: Column(
            key: const ValueKey('dashboard_inicio_tab'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NetflixBillboard(
                items: _notifier.dances + _notifier.legends,
              ),
              const SizedBox(height: 24),
              const TriviaChallenge(),
              MediaCategoryRow(
                title: 'Danzas Tradicionales Populares',
                items: _notifier.dances,
              ),
              MediaCategoryRow(
                title: 'Mitos y Leyendas Ancestrales',
                items: _notifier.legends,
              ),
              MediaCategoryRow(
                title: 'Costumbres y Festividades Locales',
                items: _notifier.customs,
              ),
              const SizedBox(height: 32),
              HistoryTimelineSection(
                events: _notifier.timelineEvents,
              ),
            ],
          ),
        );

      case 1:
        // Danzas Dedicated Tab
        return SingleChildScrollView(
          padding: const EdgeInsets.only(left: 40, right: 40, bottom: 32),
          child: Column(
            key: const ValueKey('dashboard_danzas_dedicated_tab'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Text(
                'Danzas Tradicionales',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Expresiones artísticas, sátira y devoción religiosa en las alturas de Cerro de Pasco.',
                style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.bodyMedium?.color),
              ),
              const SizedBox(height: 24),
              CustomsGrid(items: _notifier.dances),
            ],
          ),
        );

      case 2:
        // Cuentos / Leyendas Tab
        return SingleChildScrollView(
          padding: const EdgeInsets.only(left: 40, right: 40, bottom: 32),
          child: Column(
            key: const ValueKey('dashboard_cuentos_tab'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Text(
                'Leyendas y Mitología',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Relatos ancestrales transmitidos de generación en generación en los andes pasqueños.',
                style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.bodyMedium?.color),
              ),
              const SizedBox(height: 24),
              CustomsGrid(items: _notifier.legends),
            ],
          ),
        );

      case 3:
        // Costumbres Tab
        return SingleChildScrollView(
          padding: const EdgeInsets.only(left: 40, right: 40, bottom: 32),
          child: Column(
            key: const ValueKey('dashboard_costumbres_tab'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Text(
                'Costumbres e Identidad',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Las festividades, ritos y tradiciones vivas que dan identidad al pueblo de Cerro de Pasco.',
                style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.bodyMedium?.color),
              ),
              const SizedBox(height: 24),
              CustomsGrid(items: _notifier.customs),
            ],
          ),
        );

      case 4:
        // Galería Tab (Interactive Media Wall)
        return SingleChildScrollView(
          padding: const EdgeInsets.only(left: 40, right: 40, bottom: 32),
          child: Column(
            key: const ValueKey('dashboard_galeria_tab'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Text(
                'Galería Fotográfica',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Tesoros geográficos, paisajes mineros y rostros tradicionales de nuestra historia.',
                style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.bodyMedium?.color),
              ),
              const SizedBox(height: 24),
              FullGalleryGrid(
                items: _notifier.dances + _notifier.legends + _notifier.customs,
              ),
            ],
          ),
        );

      case 5:
        // Mapas Tab (Topographical interactive landmarks view)
        return SingleChildScrollView(
          padding: const EdgeInsets.only(left: 40, right: 40, bottom: 32),
          child: Column(
            key: const ValueKey('dashboard_mapas_tab'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Text(
                'Mapa de Puntos de Interés',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Explora la altitud, geografía e hitos históricos de la capital de la minería peruana.',
                style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.bodyMedium?.color),
              ),
              const SizedBox(height: 24),
              InteractiveMap(
                culturalItems: _notifier.dances + _notifier.legends + _notifier.customs,
              ),
            ],
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }
}
