import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/cultural_item.dart';
import 'package:cached_network_image/cached_network_image.dart';

class FullGalleryGrid extends StatelessWidget {
  final List<CulturalItem> items;

  const FullGalleryGrid({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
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
            'No se encontraron imágenes que coincidan con la búsqueda.',
            style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        // Determine columns count based on screen width
        final int columnCount = width > 1200 ? 4 : (width > 800 ? 3 : (width > 500 ? 2 : 1));

        // Distribute items into columns to construct a premium Masonry layout
        final List<List<int>> columnsIndices = List.generate(columnCount, (_) => []);
        for (int i = 0; i < items.length; i++) {
          columnsIndices[i % columnCount].add(i);
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(columnCount, (colIndex) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Column(
                  children: columnsIndices[colIndex].map((idx) {
                    final item = items[idx];
                    // Dynamic aspect ratio calculation based on title hash for staggered masonry look
                    final double aspectRatio = (idx % 3 == 0) 
                        ? 0.82 
                        : ((idx % 3 == 1) ? 1.35 : 1.05);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: AspectRatio(
                        aspectRatio: aspectRatio,
                        child: _GalleryImageCard(item: item, index: idx),
                      ),
                    );
                  }).toList(),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _GalleryImageCard extends StatefulWidget {
  final CulturalItem item;
  final int index;

  const _GalleryImageCard({
    required this.item,
    required this.index,
  });

  @override
  State<_GalleryImageCard> createState() => _GalleryImageCardState();
}

class _GalleryImageCardState extends State<_GalleryImageCard> {
  bool _isHovered = false;

  void _showImageOverlayDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5), // Lighter background barrier to accent the blur
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(40),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 960, maxHeight: 600),
              decoration: BoxDecoration(
                color: AppColors.slateDark.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.08),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  )
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: LayoutBuilder(
                  builder: (context, c) {
                    final isCompact = c.maxWidth < 720;

                    final imageArea = Stack(
                      children: [
                        Positioned.fill(
                          child: CachedNetworkImage(
                            imageUrl: widget.item.imageUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: AppColors.slateMedium,
                              child: const Center(
                                child: CircularProgressIndicator(color: AppColors.tealPrimary),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: AppColors.slateMedium,
                              child: const Icon(
                                Icons.image_not_supported_rounded,
                                color: AppColors.textLight,
                                size: 48,
                              ),
                            ),
                          ),
                        ),
                        // Dark glassmorphism fade inside image
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.1),
                                  Colors.black.withValues(alpha: 0.4),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );

                    final detailsArea = Container(
                      padding: const EdgeInsets.all(36.0),
                      color: AppColors.slateMedium.withValues(alpha: 0.25),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.goldBright.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: AppColors.goldBright.withValues(alpha: 0.35),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  widget.item.category.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.goldBright,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close_rounded, color: AppColors.white, size: 20),
                                onPressed: () => Navigator.pop(context),
                                tooltip: 'Cerrar vista',
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            widget.item.title,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppColors.white,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.location_on_rounded, color: AppColors.tealLight, size: 14),
                              const SizedBox(width: 6),
                              Text(
                                widget.item.location,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.tealLight,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          const Divider(color: Color(0xFF334155)),
                          const SizedBox(height: 20),
                          Expanded(
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: Text(
                                widget.item.description,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.white.withValues(alpha: 0.8),
                                  height: 1.55,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );

                    return isCompact
                        ? Column(
                            children: [
                              Expanded(flex: 4, child: imageArea),
                              Expanded(flex: 4, child: detailsArea),
                            ]
                          )
                        : Row(
                            children: [
                              Expanded(flex: 11, child: imageArea),
                              Expanded(flex: 9, child: detailsArea),
                            ],
                          );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _showImageOverlayDialog(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: _isHovered
                    ? AppColors.tealPrimary.withValues(alpha: 0.25)
                    : Colors.black.withValues(alpha: 0.08),
                blurRadius: _isHovered ? 20 : 10,
                offset: _isHovered ? const Offset(0, 6) : const Offset(0, 3),
              )
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Image Zoom Micro-animation
                AnimatedScale(
                  scale: _isHovered ? 1.06 : 1.0,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  child: CachedNetworkImage(
                    imageUrl: widget.item.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: Theme.of(context).cardColor,
                      child: const Center(
                        child: CircularProgressIndicator(color: AppColors.tealPrimary),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Theme.of(context).cardColor,
                      child: const Icon(Icons.image_not_supported_rounded, color: AppColors.textLight),
                    ),
                  ),
                ),
                
                // Dynamic overlay gradient (dims on hover to make text pop)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        _isHovered 
                            ? Colors.black.withValues(alpha: 0.85) 
                            : Colors.black.withValues(alpha: 0.65),
                      ],
                    ),
                  ),
                ),
                
                // Floating Action / Zoom Indicator
                Positioned(
                  top: 14,
                  right: 14,
                  child: AnimatedScale(
                    scale: _isHovered ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.elasticOut,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: const BoxDecoration(
                        color: AppColors.goldBright,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          )
                        ]
                      ),
                      child: const Icon(Icons.fullscreen_rounded, color: AppColors.slateDark, size: 16),
                    ),
                  ),
                ),

                // Labels at Bottom with Dynamic Height Growth (AnimatedCrossFade)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: AnimatedPadding(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    padding: EdgeInsets.all(_isHovered ? 20.0 : 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.item.location.split(',').first,
                          style: const TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.goldBright,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),
                        
                        // Cross-fades subtitle details on mouse hover
                        AnimatedCrossFade(
                          firstChild: const SizedBox.shrink(),
                          secondChild: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              widget.item.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.white.withValues(alpha: 0.8),
                                height: 1.35,
                              ),
                            ),
                          ),
                          crossFadeState: _isHovered ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                          duration: const Duration(milliseconds: 250),
                          sizeCurve: Curves.easeOutCubic,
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
