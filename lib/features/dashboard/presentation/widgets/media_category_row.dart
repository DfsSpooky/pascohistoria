import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/di/service_locator.dart';
import '../../domain/entities/cultural_item.dart';
import '../state/dashboard_notifier.dart';
import '../pages/cultural_detail_page.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MediaCategoryRow extends StatelessWidget {
  final String title;
  final List<CulturalItem> items;

  const MediaCategoryRow({
    super.key,
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 800;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
        // Dynamic Theme Category Title
        Padding(
          padding: const EdgeInsets.only(left: 8.0, bottom: 16.0),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).textTheme.titleLarge?.color,
              letterSpacing: -0.2,
            ),
          ),
        ),
        
        // Responsive Layout: Grid for desktop to use space, horizontal scroll for mobile
        if (isWide)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: screenWidth > 1200 ? 4 : (screenWidth > 950 ? 3 : 2),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              mainAxisExtent: 180,
            ),
            itemBuilder: (context, index) {
              return _NetflixMediaCard(item: items[index]);
            },
          )
        else
          SizedBox(
            height: 180,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              separatorBuilder: (context, index) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                return _NetflixMediaCard(item: items[index]);
              },
            ),
          ),
      ],
    );
  }
}

class _NetflixMediaCard extends StatefulWidget {
  final CulturalItem item;

  const _NetflixMediaCard({required this.item});

  @override
  State<_NetflixMediaCard> createState() => _NetflixMediaCardState();
}

class _NetflixMediaCardState extends State<_NetflixMediaCard> {
  bool _isHovered = false;

  String _getCulturalTag(String category) {
    switch (category.toLowerCase()) {
      case 'danza':
        return 'Folclore';
      case 'leyenda':
        return 'Relato';
      case 'costumbre':
        return 'Patrimonio';
      default:
        return 'Cultura';
    }
  }

  @override
  Widget build(BuildContext context) {
    final simulatedMatch = (widget.item.title.hashCode % 8) + 92; // Generate 92-99% match
    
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
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          width: 250,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: _isHovered ? AppColors.tealPrimary : Theme.of(context).dividerColor,
              width: _isHovered ? 2.0 : 1.0,
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: AppColors.tealPrimary.withValues(alpha: 0.35),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    )
                  ]
                : [],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Background Image
                AnimatedScale(
                  scale: _isHovered ? 1.06 : 1.0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  child: CachedNetworkImage(
                    imageUrl: widget.item.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
                      child: const Center(
                        child: CircularProgressIndicator(color: AppColors.tealPrimary),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Theme.of(context).dividerColor,
                      child: const Icon(Icons.image_not_supported_rounded, color: AppColors.textLight),
                    ),
                  ),
                ),
                
                // Muted gradient overlay
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: AppColors.cardOverlayGradient,
                    ),
                  ),
                ),
                
                // Hover Content details sliding up or showing metadata
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Text(
                              '$simulatedMatch% de coincidencia',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF46D369), // Netflix green match color
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                border: Border.all(color: AppColors.textSecondary.withValues(alpha: 0.5), width: 0.8),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: Text(
                                _getCulturalTag(widget.item.category),
                                style: const TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.white,
                          ),
                        ),
                        
                        // Action play overlay on hover
                        AnimatedCrossFade(
                          firstChild: const SizedBox.shrink(),
                          secondChild: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.play_circle_fill_rounded,
                                      color: AppColors.white,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      widget.item.category,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  widget.item.location.split(',').first,
                                  style: const TextStyle(
                                    fontSize: 9,
                                    color: AppColors.goldBright,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          crossFadeState: _isHovered ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                          duration: const Duration(milliseconds: 200),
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
