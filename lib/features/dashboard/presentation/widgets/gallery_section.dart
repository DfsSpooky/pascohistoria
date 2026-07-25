import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/cultural_item.dart';
import '../pages/cultural_detail_page.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/di/service_locator.dart';
import '../state/dashboard_notifier.dart';

class GallerySection extends StatelessWidget {
  final List<CulturalItem> items;

  const GallerySection({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    // Take a maximum of 4 items for the dashboard preview
    final previewItems = items.take(4).toList();

    if (previewItems.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
        // Section Title
        const Row(
          children: [
            Icon(Icons.photo_library_rounded, color: AppColors.tealPrimary, size: 20),
            SizedBox(width: 8),
            Text(
              'Galería de Fotos',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.slateDark,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        // Gallery row (scrolls horizontally if narrow, expands if wide)
        LayoutBuilder(
          builder: (context, constraints) {
            final double cardWidth = (constraints.maxWidth - 3 * 16) / 4;
            
            if (cardWidth < 180) {
              return SizedBox(
                height: 220,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: previewItems.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 16),
                  itemBuilder: (context, index) {
                    return SizedBox(
                      width: 200,
                      child: GalleryCard(item: previewItems[index]),
                    );
                  },
                ),
              );
            }

            return Row(
              children: previewItems.map((item) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: item == previewItems.last ? 0 : 16.0,
                    ),
                    child: SizedBox(
                      height: 220,
                      child: GalleryCard(item: item),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class GalleryCard extends StatefulWidget {
  final CulturalItem item;

  const GalleryCard({
    super.key,
    required this.item,
  });

  @override
  State<GalleryCard> createState() => _GalleryCardState();
}

class _GalleryCardState extends State<GalleryCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          final isWide = MediaQuery.of(context).size.width > 950;
          if (isWide) {
            try {
              ServiceLocator.get<DashboardNotifier>().selectItem(widget.item);
              return;
            } catch (_) {}
          }
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CulturalDetailPage(item: widget.item),
            ),
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          transform: _isHovered
              ? Matrix4.translationValues(0, -6, 0)
              : Matrix4.identity(),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: _isHovered
                    ? AppColors.tealPrimary.withValues(alpha: 0.15)
                    : Colors.black.withValues(alpha: 0.06),
                blurRadius: _isHovered ? 16 : 8,
                offset: Offset(0, _isHovered ? 8 : 4),
              )
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Image
                AnimatedScale(
                  scale: _isHovered ? 1.07 : 1.0,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  child: CachedNetworkImage(
                    imageUrl: widget.item.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: AppColors.slateLight,
                      child: const Center(
                        child: CircularProgressIndicator(color: AppColors.tealPrimary),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: AppColors.slateMedium,
                      child: const Icon(
                        Icons.image_not_supported_rounded,
                        color: AppColors.textLight,
                        size: 32,
                      ),
                    ),
                  ),
                ),

                // Gradient Overlay
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: AppColors.cardOverlayGradient,
                    ),
                  ),
                ),

                // Text Labels
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Category Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.goldBright.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            widget.item.category.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              color: AppColors.slateDark,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Title
                        Text(
                          widget.item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
