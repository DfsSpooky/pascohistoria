import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/di/service_locator.dart';
import '../state/dashboard_notifier.dart';

class DashboardHeader extends StatelessWidget {
  final String searchQuery;
  final ValueChanged<String>? onSearchChanged;

  const DashboardHeader({
    super.key,
    required this.searchQuery,
    this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 24,
        runSpacing: 16,
        children: [
          // Left side: Title and subtitle
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 260, maxWidth: 440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.tealPrimary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'DESCUBRE CERRO DE PASCO',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Theme.of(context).textTheme.titleLarge?.color ?? AppColors.slateDark,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Padding(
                  padding: EdgeInsets.only(left: 16),
                  child: Text(
                    'Tesoros de nuestra Historia y Tradición',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.tealPrimary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Search input field
          Container(
            width: 240,
            height: 40,
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Theme.of(context).dividerColor),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x02000000),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                )
              ],
            ),
            child: TextField(
              onChanged: onSearchChanged,
              controller: TextEditingController()..text = searchQuery..selection = TextSelection.fromPosition(TextPosition(offset: searchQuery.length)),
              decoration: const InputDecoration(
                hintText: 'Buscar danzas, leyendas...',
                hintStyle: TextStyle(fontSize: 13, color: AppColors.textLight),
                prefixIcon: Icon(Icons.search_rounded, size: 18, color: AppColors.textLight),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              ),
              style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.titleLarge?.color),
            ),
          ),
          
          // Quick actions (Notifications & Profile) grouped in a small non-overflowing Row
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Ambient Music Toggle Button
              AnimatedBuilder(
                animation: ServiceLocator.get<DashboardNotifier>(),
                builder: (context, child) {
                  final notifier = ServiceLocator.get<DashboardNotifier>();
                  final isPlaying = notifier.isBgMusicPlaying;
                  return Tooltip(
                    message: isPlaying ? 'Silenciar música de fondo' : 'Reproducir música de fondo',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: notifier.toggleBgMusic,
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isPlaying ? AppColors.tealLight.withValues(alpha: 0.15) : Colors.transparent,
                            shape: BoxShape.circle,
                            border: Border.all(color: Theme.of(context).dividerColor),
                          ),
                          child: Icon(
                            isPlaying ? Icons.music_note_rounded : Icons.music_off_rounded,
                            color: isPlaying ? AppColors.tealMedium : AppColors.textLight,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 16),
              
              // Notification button with badge
              AnimatedBuilder(
                animation: ServiceLocator.get<DashboardNotifier>(),
                builder: (context, child) {
                  final notifier = ServiceLocator.get<DashboardNotifier>();
                  final count = notifier.unreadNotificationsCount;
                  return Stack(
                    alignment: Alignment.topRight,
                    children: [
                      _HeaderIconButton(
                        icon: Icons.notifications_none_rounded,
                        tooltip: 'Notificaciones',
                        onTap: () => _showNotificationsDialog(context, notifier),
                      ),
                      if (count > 0)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: AppColors.goldBright,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Theme.of(context).cardColor,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(width: 16),
              
              // Profile capsule
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _showProfileDialog(context),
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Theme.of(context).dividerColor),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x05000000),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        )
                      ],
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 14,
                          backgroundColor: AppColors.tealPrimary,
                          child: Icon(
                            Icons.person_rounded,
                            size: 16,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Explorador',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).textTheme.titleMedium?.color,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: AppColors.textLight,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showProfileDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Theme.of(context).dividerColor, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Perfil de Explorador',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.titleLarge?.color,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Avatar & Level
                const CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.tealPrimary,
                  child: Icon(Icons.person_rounded, size: 40, color: AppColors.white),
                ),
                const SizedBox(height: 16),
                Text(
                  'Explorador Pasqueño',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.titleLarge?.color,
                  ),
                ),
                const Text(
                  'Nivel 2 • Historiador Iniciado',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.tealPrimary,
                  ),
                ),
                const SizedBox(height: 20),
                
                // XP Progress Bar
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Experiencia (XP)',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).textTheme.bodyMedium?.color,
                          ),
                        ),
                        Text(
                          '350 / 500 XP',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.titleMedium?.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: 350 / 500,
                        minHeight: 8,
                        backgroundColor: Theme.of(context).dividerColor,
                        color: AppColors.tealPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                
                // Achievements List
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Medallas Obtenidas',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                
                _buildAchievementRow(
                  context,
                  icon: '🎖️',
                  title: 'Primeros Pasos',
                  desc: 'Exploraste tu primera leyenda tradicional.',
                ),
                const SizedBox(height: 10),
                _buildAchievementRow(
                  context,
                  icon: '💡',
                  title: 'Erudito Local',
                  desc: 'Respondiste correctamente tu primera trivia.',
                ),
                const SizedBox(height: 24),
                
                // Info Text
                Text(
                  'Completa trivias y lee cuentos para subir de nivel y obtener nuevas insignias.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontStyle: FontStyle.italic,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAchievementRow(
    BuildContext context, {
    required String icon,
    required String title,
    required String desc,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).dividerColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.titleMedium?.color,
                  ),
                ),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showNotificationsDialog(BuildContext context, DashboardNotifier notifier) {
    showDialog(
      context: context,
      builder: (context) {
        return AnimatedBuilder(
          animation: notifier,
          builder: (context, child) {
            final list = notifier.notifications;
            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                width: 420,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Theme.of(context).dividerColor, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 25,
                      offset: const Offset(0, 10),
                    )
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title Bar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Notificaciones',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.titleLarge?.color,
                          ),
                        ),
                        if (notifier.unreadNotificationsCount > 0)
                          TextButton(
                            onPressed: () {
                              notifier.markAllNotificationsAsRead();
                            },
                            child: const Text(
                              'Marcar leídas',
                              style: TextStyle(fontSize: 12, color: AppColors.tealPrimary, fontWeight: FontWeight.bold),
                            ),
                          ),
                      ],
                    ),
                    const Divider(height: 24),
                    
                    // List
                    if (list.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Text(
                            'No tienes notificaciones.',
                            style: TextStyle(fontSize: 13, color: AppColors.textLight),
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: list.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final notif = list[index];
                            return InkWell(
                              onTap: () {
                                notifier.markNotificationAsRead(notif.id);
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: notif.isRead
                                      ? Colors.transparent
                                      : AppColors.tealPrimary.withValues(alpha: 0.04),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: notif.isRead
                                        ? Theme.of(context).dividerColor.withValues(alpha: 0.5)
                                        : AppColors.tealPrimary.withValues(alpha: 0.2),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(notif.icon, style: const TextStyle(fontSize: 22)),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  notif.title,
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.bold,
                                                    color: Theme.of(context).textTheme.titleMedium?.color,
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                notif.timestamp,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  color: AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            notif.message,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Theme.of(context).textTheme.bodyMedium?.color,
                                              height: 1.4,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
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
      },
    );
  }
}

class _HeaderIconButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    this.onTap,
  });

  @override
  State<_HeaderIconButton> createState() => _HeaderIconButtonState();
}

class _HeaderIconButtonState extends State<_HeaderIconButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Tooltip(
        message: widget.tooltip,
        child: GestureDetector(
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _isHovered 
                  ? Theme.of(context).dividerColor.withValues(alpha: 0.4) 
                  : Theme.of(context).cardColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: _isHovered ? AppColors.tealMedium.withValues(alpha: 0.3) : Theme.of(context).dividerColor,
              ),
            ),
            child: Icon(
              widget.icon,
              color: _isHovered ? AppColors.tealPrimary : AppColors.textSecondary,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}
