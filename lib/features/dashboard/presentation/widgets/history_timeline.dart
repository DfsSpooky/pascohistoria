import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/timeline_event.dart';

class HistoryTimelineSection extends StatelessWidget {
  final List<TimelineEvent> events;

  const HistoryTimelineSection({
    super.key,
    required this.events,
  });

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
        // Header
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 8,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.history_edu_rounded, color: AppColors.tealPrimary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Historias de la Ciudad',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.titleLarge?.color,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
            TextButton.icon(
              onPressed: () => _showAllEventsDialog(context),
              icon: const Icon(Icons.arrow_right_alt_rounded, size: 18),
              label: const Text(
                'Ver Más',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.tealPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        
        // Horizontal Timeline Layout
        LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 900;
            
            if (isCompact) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: SizedBox(
                  width: 900,
                  child: _buildTimelineContent(context, events),
                ),
              );
            }
            
            return _buildTimelineContent(context, events);
          },
        ),
      ],
    );
  }

  void _showAllEventsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: 600,
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Theme.of(context).dividerColor, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.history_edu_rounded, color: AppColors.tealPrimary, size: 24),
                        const SizedBox(width: 10),
                        Text(
                          'Línea de Tiempo Completa',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.titleLarge?.color,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Cronología histórica y evolución de Cerro de Pasco a lo largo de los siglos.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
                const Divider(height: 32),
                
                // Scrollable Timeline List
                Expanded(
                  child: ListView.builder(
                    itemCount: events.length,
                    itemBuilder: (context, index) {
                      final event = events[index];
                      final isLast = index == events.length - 1;
                      final dotColor = index % 3 == 0 
                          ? AppColors.tealPrimary 
                          : (index % 3 == 1 ? AppColors.goldBright : AppColors.tealMedium);

                      return IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. Year Column
                            SizedBox(
                              width: 70,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 2.0),
                                child: Text(
                                  event.year,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color: dotColor,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ),
                            ),
                            
                            // 2. Connector Column
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Column(
                                children: [
                                  Container(
                                    width: 14,
                                    height: 14,
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).cardColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: dotColor, width: 3),
                                    ),
                                  ),
                                  if (!isLast)
                                    Expanded(
                                      child: Container(
                                        width: 2,
                                        color: Theme.of(context).dividerColor,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            
                            // 3. Details Column
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 24.0, left: 4),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      event.title,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context).textTheme.titleMedium?.color,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      event.description,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: Theme.of(context).textTheme.bodyMedium?.color,
                                        height: 1.45,
                                      ),
                                    ),
                                    if (event.historicalContext.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        event.historicalContext,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontStyle: FontStyle.italic,
                                          color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.8),
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.center,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cerrar', style: TextStyle(color: AppColors.tealPrimary, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTimelineContent(BuildContext context, List<TimelineEvent> items) {
    return Stack(
      children: [
        // Connecting line
        Positioned(
          left: 150,
          right: 150,
          top: 12,
          child: Container(
            height: 2.5,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.tealPrimary.withValues(alpha: 0.1),
                  AppColors.tealPrimary.withValues(alpha: 0.6),
                  AppColors.goldBright.withValues(alpha: 0.6),
                  AppColors.tealPrimary.withValues(alpha: 0.1),
                ],
              ),
            ),
          ),
        ),
        
        // Milestones
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(items.length, (index) {
            final milestone = items[index];
            final dotColor = index == 0
                ? AppColors.tealPrimary
                : (index == 1 ? AppColors.goldBright : AppColors.tealMedium);

            return Expanded(
              child: Column(
                children: [
                  // Node dot
                  Container(
                    width: 24,
                    height: 24,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: dotColor,
                        width: 4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: dotColor.withValues(alpha: 0.3),
                          blurRadius: 8,
                          spreadRadius: 2,
                        )
                      ],
                    ),
                    child: Center(
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  
                  // Milestone Details Card
                  _MilestoneCard(milestone: milestone, accentColor: dotColor),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _MilestoneCard extends StatefulWidget {
  final TimelineEvent milestone;
  final Color accentColor;

  const _MilestoneCard({
    required this.milestone,
    required this.accentColor,
  });

  @override
  State<_MilestoneCard> createState() => _MilestoneCardState();
}

class _MilestoneCardState extends State<_MilestoneCard> {
  bool _isHovered = false;

  void _showHistoricalDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.history_edu_rounded, color: widget.accentColor),
              const SizedBox(width: 10),
              Text(
                'Hito Histórico: ${widget.milestone.year}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.milestone.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: widget.accentColor,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.milestone.description,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slateMedium,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                const Text(
                  'Contexto Histórico Ampliado:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.milestone.historicalContext,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Entendido'),
            ),
          ],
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
        onTap: () => _showHistoricalDetails(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 12),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isHovered ? widget.accentColor.withValues(alpha: 0.3) : Theme.of(context).dividerColor,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: _isHovered ? widget.accentColor.withValues(alpha: 0.08) : const Color(0x03000000),
                blurRadius: _isHovered ? 16 : 8,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.milestone.year,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: widget.accentColor,
                    ),
                  ),
                  Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.textLight.withValues(alpha: 0.7),
                    size: 18,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                widget.milestone.title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slateDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.milestone.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: widget.accentColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'Actividad Histórica (Simulada)',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textLight,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Custom Chart Painter
              Container(
                height: 60,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CustomPaint(
                  painter: MiniChartPainter(
                    data: widget.milestone.chartData,
                    type: widget.milestone.chartType,
                    color: widget.accentColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// MiniChartPainter (unchanged but cleaned for timeline compatibility)
class MiniChartPainter extends CustomPainter {
  final List<double> data;
  final TimelineChartType type;
  final Color color;

  MiniChartPainter({
    required this.data,
    required this.type,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final double widthStep = size.width / (data.length - 1);
    
    if (type == TimelineChartType.bar) {
      paint.style = PaintingStyle.fill;
      final double barWidth = (size.width / data.length) * 0.6;
      final double spacing = (size.width / data.length) * 0.4;
      
      for (int i = 0; i < data.length; i++) {
        final double h = data[i] * size.height * 0.85;
        final double x = (i * (barWidth + spacing)) + (spacing / 2);
        final double y = size.height - h;

        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barWidth, h),
          const Radius.circular(4),
        );
        
        final barPaint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color,
              color.withValues(alpha: 0.4),
            ],
          ).createShader(Rect.fromLTWH(x, y, barWidth, h));
          
        canvas.drawRRect(rect, barPaint);
      }
    } else if (type == TimelineChartType.line) {
      final path = Path();
      path.moveTo(0, size.height - (data[0] * size.height * 0.8));

      for (int i = 1; i < data.length; i++) {
        final x1 = (i - 1) * widthStep;
        final y1 = size.height - (data[i - 1] * size.height * 0.8);
        final x2 = i * widthStep;
        final y2 = size.height - (data[i] * size.height * 0.8);
        
        path.cubicTo(
          x1 + widthStep / 2, y1,
          x1 + widthStep / 2, y2,
          x2, y2,
        );
      }
      canvas.drawPath(path, paint);
    } else if (type == TimelineChartType.area) {
      final path = Path();
      final fillPath = Path();
      
      path.moveTo(0, size.height - (data[0] * size.height * 0.8));
      fillPath.moveTo(0, size.height);
      fillPath.lineTo(0, size.height - (data[0] * size.height * 0.8));

      for (int i = 1; i < data.length; i++) {
        final x1 = (i - 1) * widthStep;
        final y1 = size.height - (data[i - 1] * size.height * 0.8);
        final x2 = i * widthStep;
        final y2 = size.height - (data[i] * size.height * 0.8);

        path.cubicTo(
          x1 + widthStep / 2, y1,
          x1 + widthStep / 2, y2,
          x2, y2,
        );
        
        fillPath.cubicTo(
          x1 + widthStep / 2, y1,
          x1 + widthStep / 2, y2,
          x2, y2,
        );
      }
      
      fillPath.lineTo(size.width, size.height);
      fillPath.close();

      final fillPaint = Paint()
        ..style = PaintingStyle.fill
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.35),
            color.withValues(alpha: 0.01),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

      canvas.drawPath(fillPath, fillPaint);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant MiniChartPainter oldDelegate) {
    return oldDelegate.data != data || oldDelegate.type != type || oldDelegate.color != color;
  }
}
