// ignore_for_file: avoid_web_libraries_in_flutter
// ignore_for_file: deprecated_member_use

import 'dart:js' as js;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/di/service_locator.dart';
import '../../domain/entities/cultural_item.dart';
import '../state/dashboard_notifier.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../widgets/audio_guide_player.dart';
import '../widgets/video_presentation_player.dart';

class CulturalDetailPage extends StatelessWidget {
  final CulturalItem item;

  const CulturalDetailPage({
    super.key,
    required this.item,
  });

  void _printStory(BuildContext context) {
    if (kIsWeb) {
      try {
        final paragraphsHtml = item.description
            .split('\n\n')
            .map((p) => '<p>${p.replaceAll('\n', '<br>')}</p>')
            .join('');

        // Wrap the native browser document as a JsObject
        final jsDocument = js.JsObject.fromBrowserObject(js.context['document']);

        // Create the iframe element via JsObject
        final jsIframe = js.JsObject.fromBrowserObject(
          jsDocument.callMethod('createElement', ['iframe']),
        );
        
        jsIframe['style']['position'] = 'fixed';
        jsIframe['style']['right'] = '0';
        jsIframe['style']['bottom'] = '0';
        jsIframe['style']['width'] = '0';
        jsIframe['style']['height'] = '0';
        jsIframe['style']['border'] = '0';
        
        // Append iframe to body
        final jsBody = js.JsObject.fromBrowserObject(jsDocument['body']);
        jsBody.callMethod('appendChild', [jsIframe]);

        final jsWindow = js.JsObject.fromBrowserObject(jsIframe['contentWindow']);
        final jsDoc = js.JsObject.fromBrowserObject(jsWindow['document']);

        final htmlContent = '''
        <html>
          <head>
            <title>Cuento: ${item.title}</title>
            <style>
              @import url('https://fonts.googleapis.com/css2?family=Playfair+Display:ital,wght@0,400;0,700;1,400&family=Outfit:wght@300;400;600&display=swap');
              body {
                font-family: 'Outfit', sans-serif;
                background-color: #fff;
                color: #1a1a1a;
                margin: 0;
                padding: 40px;
              }
              .storybook {
                max-width: 800px;
                margin: 0 auto;
                border: 4px double #d4af37; /* Elegant gold border */
                padding: 40px;
                position: relative;
              }
              h1 {
                font-family: 'Playfair Display', serif;
                font-size: 36px;
                color: #8b0000; /* Deep red crimson */
                text-align: center;
                margin-top: 0;
                margin-bottom: 5px;
              }
              .subtitle {
                font-family: 'Playfair Display', serif;
                font-style: italic;
                font-size: 18px;
                color: #555;
                text-align: center;
                margin-bottom: 30px;
              }
              .metadata {
                text-align: center;
                font-size: 12px;
                color: #777;
                letter-spacing: 1px;
                margin-bottom: 40px;
                text-transform: uppercase;
                border-bottom: 1px solid #eee;
                padding-bottom: 20px;
              }
              .content p {
                font-size: 16px;
                line-height: 1.8;
                text-align: justify;
                margin-bottom: 20px;
                text-indent: 30px;
              }
              .content p:first-of-type {
                text-indent: 0;
              }
              .content p:first-of-type::first-letter {
                font-family: 'Playfair Display', serif;
                font-size: 60px;
                float: left;
                line-height: 40px;
                padding-top: 4px;
                padding-right: 8px;
                padding-left: 3px;
                color: #8b0000;
                font-weight: bold;
              }
              .footer {
                margin-top: 50px;
                text-align: center;
                font-size: 12px;
                color: #999;
                border-top: 1px solid #eee;
                padding-top: 20px;
              }
              @media print {
                body { padding: 0; }
                .storybook { border: none; padding: 0; }
              }
            </style>
          </head>
          <body>
            <div class="storybook">
              <h1>${item.title}</h1>
              <div class="subtitle">${item.subtitle}</div>
              <div class="metadata">Leyendas de Cerro de Pasco • Origen: ${item.location}</div>
              
              <div class="content">
                $paragraphsHtml
              </div>
              
              <div class="footer">
                © Pasco Historia y Cultura - Preservando la tradición oral andina
              </div>
            </div>
          </body>
        </html>
        ''';

        jsDoc.callMethod('open');
        jsDoc.callMethod('write', [htmlContent]);
        jsDoc.callMethod('close');

        jsWindow.callMethod('focus');
        jsWindow.callMethod('print');
        
        // Remove the iframe safely from body
        jsBody.callMethod('removeChild', [jsIframe]);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al abrir la ventana de impresión: $e')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La impresión directa solo está disponible en la versión Web.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          // Header Sliver AppBar with Hero Image
          SliverAppBar(
            expandedHeight: 380,
            pinned: true,
            backgroundColor: AppColors.slateDark,
            iconTheme: const IconThemeData(color: AppColors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: item.id,
                    child: CachedNetworkImage(
                      imageUrl: item.imageUrl,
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
                  if (item.videoUrl != null && item.videoUrl!.isNotEmpty)
                    Positioned.fill(
                      child: VideoPresentationPlayer(
                        videoUrl: item.videoUrl,
                        autoPlay: true,
                        startMuted: true,
                      ),
                    ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black45,
                          Colors.transparent,
                          Colors.black87,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Main Body Content
          SliverToBoxAdapter(
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 900),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Row for category badge and location
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.tealMedium.withValues(alpha: 0.15) : AppColors.tealLight,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: isDark ? AppColors.tealMedium.withValues(alpha: 0.3) : Colors.transparent,
                            ),
                          ),
                          child: Text(
                            item.category.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.tealLight : AppColors.tealPrimary,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.location_on_rounded, color: AppColors.goldBright, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              item.location,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).textTheme.bodyMedium?.color,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    
                    // Main Title
                    Text(
                      item.title,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.subtitle,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.tealLight : AppColors.tealPrimary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Main Summary / Story Box
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Theme.of(context).dividerColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                item.category.toLowerCase() == 'leyenda' ? 'El Relato Ancestral' : 'Resumen',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).textTheme.titleLarge?.color,
                                ),
                              ),
                              if (item.category.toLowerCase() == 'leyenda')
                                ElevatedButton.icon(
                                  onPressed: () => _printStory(context),
                                  icon: const Icon(Icons.print_rounded, size: 16),
                                  label: const Text('Imprimir Cuento'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.tealPrimary.withValues(alpha: 0.15),
                                    foregroundColor: AppColors.tealPrimary,
                                    side: const BorderSide(color: AppColors.tealPrimary, width: 1.2),
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            item.description,
                            style: TextStyle(
                              fontSize: 15,
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    if (item.videoUrl != null && item.videoUrl!.isNotEmpty) ...[
                      VideoPresentationPlayer(videoUrl: item.videoUrl),
                      const SizedBox(height: 32),
                    ],
                    AudioGuidePlayer(audioUrl: item.audioUrl),
                    const SizedBox(height: 32),
                    
                    // Detailed Information Sections
                    Text(
                      'Detalles Históricos y Tradición',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Render details array
                    ...item.details.map((detail) {
                      final parts = detail.split(': ');
                      final hasHeader = parts.length > 1;
                      final headerText = hasHeader ? parts[0] : '';
                      final contentText = hasHeader ? parts[1] : detail;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 6),
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.goldBright,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (hasHeader) ...[
                                    Text(
                                      headerText,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context).textTheme.titleMedium?.color,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                  ],
                                  Text(
                                    contentText,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Theme.of(context).textTheme.bodyMedium?.color,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    
                    const SizedBox(height: 40),
                    
                    // Back Action Button
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          try {
                            final notifier = ServiceLocator.get<DashboardNotifier>();
                            if (notifier.selectedItem?.id == item.id) {
                              notifier.selectItem(null); // Close side-sheet
                              return;
                            }
                          } catch (_) {}
                          Navigator.pop(context); // Fallback normal navigator pop
                        },
                        icon: const Icon(Icons.arrow_back_rounded),
                        label: const Text('Volver al Dashboard'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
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
}
