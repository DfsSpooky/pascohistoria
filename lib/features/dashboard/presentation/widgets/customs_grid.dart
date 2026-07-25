import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/cultural_item.dart';
import '../pages/cultural_detail_page.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/di/service_locator.dart';
import '../state/dashboard_notifier.dart';

class CustomsGrid extends StatefulWidget {
  final List<CulturalItem> items;

  const CustomsGrid({
    super.key,
    required this.items,
  });

  @override
  State<CustomsGrid> createState() => _CustomsGridState();
}

class _CustomsGridState extends State<CustomsGrid> {
  int _currentPage = 0;
  static const int _itemsPerPage = 6;

  @override
  void didUpdateWidget(CustomsGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset to first page if the item list changes (e.g. search query changed)
    if (oldWidget.items != widget.items) {
      _currentPage = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Center(
          child: Text(
            'No se encontraron costumbres que coincidan con la búsqueda.',
            style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color),
          ),
        ),
      );
    }

    final totalPages = (widget.items.length / _itemsPerPage).ceil();
    final startIndex = _currentPage * _itemsPerPage;
    final endIndex = (startIndex + _itemsPerPage) > widget.items.length 
        ? widget.items.length 
        : (startIndex + _itemsPerPage);
    final paginatedItems = widget.items.sublist(startIndex, endIndex);

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        // Calculate dynamic column count based on available workspace width
        final int crossAxisCount = width > 1100 ? 3 : (width > 700 ? 2 : 1);

        return Column(
          children: [
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: paginatedItems.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                mainAxisExtent: 380, // Restricts heights to remain uniform
              ),
              itemBuilder: (context, index) {
                return _CustomCard(item: paginatedItems[index]);
              },
            ),
            if (totalPages > 1) ...[
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Back button
                  IconButton.filledTonal(
                    onPressed: _currentPage > 0 
                        ? () => setState(() => _currentPage--) 
                        : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: Theme.of(context).cardColor,
                      disabledBackgroundColor: Theme.of(context).cardColor.withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'Página ${_currentPage + 1} de $totalPages',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.titleMedium?.color,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Next button
                  IconButton.filledTonal(
                    onPressed: _currentPage < totalPages - 1 
                        ? () => setState(() => _currentPage++) 
                        : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: Theme.of(context).cardColor,
                      disabledBackgroundColor: Theme.of(context).cardColor.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _CustomCard extends StatefulWidget {
  final CulturalItem item;

  const _CustomCard({required this.item});

  @override
  State<_CustomCard> createState() => _CustomCardState();
}

class _CustomCardState extends State<_CustomCard> {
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
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          transform: _isHovered ? Matrix4.diagonal3Values(1.06, 1.06, 1.0) : Matrix4.identity(),
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isHovered 
                  ? AppColors.tealPrimary
                  : Theme.of(context).dividerColor,
              width: _isHovered ? 2.0 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: _isHovered 
                    ? AppColors.tealPrimary.withValues(alpha: 0.3) 
                    : const Color(0x33000000),
                blurRadius: _isHovered ? 24 : 8,
                spreadRadius: _isHovered ? 1 : 0,
                offset: _isHovered ? const Offset(0, 8) : const Offset(0, 4),
              )
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top: Image
                SizedBox(
                  height: 180,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedScale(
                        scale: _isHovered ? 1.07 : 1.0,
                        duration: const Duration(milliseconds: 450),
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
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.goldBright,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.location_on_rounded, color: AppColors.slateDark, size: 10),
                              const SizedBox(width: 4),
                              Text(
                                widget.item.location.split(',').first,
                                style: const TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.slateDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Bottom: Metadata Info
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.item.category.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppColors.tealPrimary,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).textTheme.titleLarge?.color,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              widget.item.description,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context).textTheme.bodyMedium?.color,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                        
                        // Explore Link
                        Row(
                          children: [
                            Text(
                              'Saber más',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: _isHovered ? AppColors.tealMedium : AppColors.tealPrimary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            AnimatedSlide(
                              offset: _isHovered ? const Offset(0.2, 0) : Offset.zero,
                              duration: const Duration(milliseconds: 200),
                              child: Icon(
                                Icons.arrow_forward_rounded,
                                size: 14,
                                color: _isHovered ? AppColors.tealMedium : AppColors.tealPrimary,
                              ),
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
        ),
      ),
    );
  }
}
