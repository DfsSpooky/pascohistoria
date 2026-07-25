import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/cultural_item.dart';
import '../pages/cultural_detail_page.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/di/service_locator.dart';
import '../state/dashboard_notifier.dart';

class CardsSection extends StatelessWidget {
  final CulturalItem? danceItem;
  final CulturalItem? legendItem;

  const CardsSection({
    super.key,
    this.danceItem,
    this.legendItem,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isCompact = constraints.maxWidth < 800;

        return isCompact
            ? Column(
                children: [
                  _DanzasCard(isCompact: true, item: danceItem),
                  const SizedBox(height: 24),
                  _CuentosCard(isCompact: true, item: legendItem),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: _DanzasCard(isCompact: false, item: danceItem),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 2,
                    child: _CuentosCard(isCompact: false, item: legendItem),
                  ),
                ],
              );
      },
    );
  }
}

class _DanzasCard extends StatefulWidget {
  final bool isCompact;
  final CulturalItem? item;

  const _DanzasCard({
    required this.isCompact,
    this.item,
  });

  @override
  State<_DanzasCard> createState() => _DanzasCardState();
}

class _DanzasCardState extends State<_DanzasCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    if (widget.item == null) {
      return const SizedBox(
        height: 260,
        child: Card(child: Center(child: CircularProgressIndicator())),
      );
    }

    final cardContent = widget.isCompact
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 160,
                child: _buildImageSection(widget.item!),
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: _buildInfoSection(widget.item!),
              ),
            ],
          )
        : Row(
            children: [
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.all(28.0),
                  child: _buildInfoSection(widget.item!),
                ),
              ),
              Expanded(
                flex: 3,
                child: _buildImageSection(widget.item!),
              ),
            ],
          );

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: widget.isCompact ? null : 260,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isHovered ? AppColors.tealPrimary.withValues(alpha: 0.3) : Theme.of(context).dividerColor,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered ? const Color(0x0C000000) : const Color(0x04000000),
              blurRadius: _isHovered ? 20 : 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: cardContent,
        ),
      ),
    );
  }

  Widget _buildInfoSection(CulturalItem item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.tealLight,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            item.category.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: AppColors.tealPrimary,
              letterSpacing: 1.0,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          item.title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.slateDark,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          item.description,
          maxLines: widget.isCompact ? 3 : 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 20),
        
        // Explore Button with Detail Page Trigger
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: AppColors.accentButtonGradient,
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: AppColors.tealPrimary.withValues(alpha: 0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ]
                : [],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                final isWide = MediaQuery.of(context).size.width > 950;
                if (isWide) {
                  try {
                    ServiceLocator.get<DashboardNotifier>().selectItem(item);
                    return;
                  } catch (_) {}
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CulturalDetailPage(item: item),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(30),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Explorar',
                      style: TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedHorizontalMove(
                      isTriggered: _isHovered,
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.white,
                        size: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImageSection(CulturalItem item) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedScale(
          scale: _isHovered ? 1.08 : 1.0,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
          child: CachedNetworkImage(
            imageUrl: item.imageUrl,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: AppColors.slateLight,
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.tealPrimary),
              ),
            ),
            errorWidget: (context, url, error) => Container(
              color: AppColors.tealPrimary.withValues(alpha: 0.1),
              child: const Icon(
                Icons.music_note_rounded,
                size: 48,
                color: AppColors.tealPrimary,
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            color: _isHovered
                ? Colors.black.withValues(alpha: 0.05)
                : Colors.black.withValues(alpha: 0.15),
          ),
        ),
      ],
    );
  }
}

class _CuentosCard extends StatefulWidget {
  final bool isCompact;
  final CulturalItem? item;

  const _CuentosCard({
    required this.isCompact,
    this.item,
  });

  @override
  State<_CuentosCard> createState() => _CuentosCardState();
}

class _CuentosCardState extends State<_CuentosCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    if (widget.item == null) {
      return const SizedBox(
        height: 260,
        child: Card(child: Center(child: CircularProgressIndicator())),
      );
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: widget.isCompact ? null : 260,
        padding: const EdgeInsets.all(28.0),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isHovered ? AppColors.goldBright.withValues(alpha: 0.4) : Theme.of(context).dividerColor,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered ? const Color(0x0C000000) : const Color(0x04000000),
              blurRadius: _isHovered ? 20 : 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.goldLight,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    widget.item!.category.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.goldAccent,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.item!.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.slateDark,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.item!.description,
                  maxLines: widget.isCompact ? 4 : 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
            if (widget.isCompact) const SizedBox(height: 24),
            
            // Interactive Link with Navigation Trigger
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () {
                  final isWide = MediaQuery.of(context).size.width > 950;
                  if (isWide && widget.item != null) {
                    try {
                      ServiceLocator.get<DashboardNotifier>().selectItem(widget.item);
                      return;
                    } catch (_) {}
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CulturalDetailPage(item: widget.item!),
                    ),
                  );
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Saber más',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: _isHovered ? AppColors.goldAccent : AppColors.tealPrimary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    AnimatedHorizontalMove(
                      isTriggered: _isHovered,
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        color: _isHovered ? AppColors.goldAccent : AppColors.tealPrimary,
                        size: 16,
                      ),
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

class AnimatedHorizontalMove extends StatelessWidget {
  final Widget child;
  final bool isTriggered;

  const AnimatedHorizontalMove({
    super.key,
    required this.child,
    required this.isTriggered,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      offset: isTriggered ? const Offset(0.2, 0) : Offset.zero,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      child: child,
    );
  }
}
