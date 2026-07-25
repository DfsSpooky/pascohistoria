enum CulturalItemType { dance, legend, custom }

class CulturalItem {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String imageUrl;
  final String category;
  final CulturalItemType type;
  
  // Details for rich visualization on detail pages
  final List<String> details;
  final String location;
  
  // Geographic coordinates for maps integration
  final double? latitude;
  final double? longitude;

  // Audio guide URL for audioplayback
  final String? audioUrl;

  // Video presentation URL for playback
  final String? videoUrl;

  const CulturalItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.imageUrl,
    required this.category,
    required this.type,
    required this.details,
    required this.location,
    this.latitude,
    this.longitude,
    this.audioUrl,
    this.videoUrl,
  });
}
