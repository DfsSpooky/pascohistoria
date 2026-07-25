import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/di/service_locator.dart';
import '../../domain/entities/cultural_item.dart';
import '../state/dashboard_notifier.dart';
import '../pages/cultural_detail_page.dart';
import 'package:cached_network_image/cached_network_image.dart';

class NetflixBillboard extends StatefulWidget {
  final List<CulturalItem> items;

  const NetflixBillboard({
    super.key,
    required this.items,
  });

  @override
  State<NetflixBillboard> createState() => _NetflixBillboardState();
}

class _NetflixBillboardState extends State<NetflixBillboard> {
  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Start auto-rotation timer every 7 seconds
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 7), (timer) {
      if (widget.items.isNotEmpty) {
        setState(() {
          _currentIndex = (_currentIndex + 1) % widget.items.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    
    final featuredItem = widget.items[_currentIndex];
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 800;
    final simulatedMatch = (featuredItem.title.hashCode % 8) + 92;

    return Container(
      width: double.infinity,
      height: isWide ? 400 : 280,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2F2F2F), width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background Image with cross-fade transition
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 1000),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: CachedNetworkImage(
                key: ValueKey('billboard_img_${featuredItem.id}'),
                imageUrl: featuredItem.imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                alignment: Alignment.center,
                placeholder: (context, url) => Container(
                  color: const Color(0xFF141414),
                  child: const Center(
                    child: CircularProgressIndicator(color: AppColors.tealPrimary),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: const Color(0xFF1F1F1F),
                  child: const Icon(Icons.image_not_supported_rounded, color: AppColors.textLight),
                ),
              ),
            ),
            
            // Heavy Netflix black vignette fade
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.3),
                      Colors.black.withValues(alpha: 0.1),
                      Colors.black.withValues(alpha: 0.8),
                      Colors.black, // Fades completely to black at bottom
                    ],
                  ),
                ),
              ),
            ),

            // Left side gradient shadow to make text readable
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.black.withValues(alpha: 0.75),
                      Colors.black.withValues(alpha: 0.4),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Carousel indicators (Bottom Right)
            Positioned(
              right: 24,
              bottom: 24,
              child: Row(
                children: List.generate(widget.items.length, (index) {
                  final active = index == _currentIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 16 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? AppColors.tealPrimary : AppColors.white.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),

            // Content Overlay
            Positioned(
              bottom: 24,
              left: isWide ? 40 : 20,
              right: isWide ? 100 : 80, // Leave space for indicators
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                child: Column(
                  key: ValueKey('billboard_content_${featuredItem.id}'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.movie_rounded, color: AppColors.tealPrimary, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'CULTURAL ORIGINAL'.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                            letterSpacing: 2.0,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Title
                    Text(
                      featuredItem.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Playfair Display',
                        fontSize: isWide ? 38 : 24,
                        fontWeight: FontWeight.w900,
                        color: AppColors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    
                    // Metadata
                    Row(
                      children: [
                        Text(
                          '$simulatedMatch% de coincidencia',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF46D369),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '2026',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white.withValues(alpha: 0.8),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.textSecondary, width: 0.8),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            featuredItem.category.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Subtitle / short desc
                    if (isWide)
                      Container(
                        constraints: const BoxConstraints(maxWidth: 550),
                        child: Text(
                          featuredItem.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.white.withValues(alpha: 0.85),
                            height: 1.45,
                          ),
                        ),
                      ),
                    
                    const SizedBox(height: 20),
                    
                    // Action buttons
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            final isWideScreen = MediaQuery.of(context).size.width > 950;
                            if (isWideScreen) {
                              try {
                                ServiceLocator.get<DashboardNotifier>().selectItem(featuredItem);
                                return;
                              } catch (_) {}
                            }
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CulturalDetailPage(item: featuredItem),
                              ),
                            );
                          },
                          icon: const Icon(Icons.info_outline_rounded, color: AppColors.black, size: 18),
                          label: const Text('Ver Detalles'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.white,
                            foregroundColor: AppColors.black,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        
                        // Sound control inside billboard
                        AnimatedBuilder(
                          animation: ServiceLocator.get<DashboardNotifier>(),
                          builder: (context, child) {
                            final notifier = ServiceLocator.get<DashboardNotifier>();
                            final isPlaying = notifier.isBgMusicPlaying;
                            return ElevatedButton.icon(
                              onPressed: notifier.toggleBgMusic,
                              icon: Icon(
                                isPlaying ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                                color: AppColors.white,
                                size: 18,
                              ),
                              label: Text(isPlaying ? 'Silenciar' : 'Música'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.white.withValues(alpha: 0.2),
                                foregroundColor: AppColors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
