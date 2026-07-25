import '../../domain/entities/cultural_item.dart';

class CulturalItemModel extends CulturalItem {
  const CulturalItemModel({
    required super.id,
    required super.title,
    required super.subtitle,
    required super.description,
    required super.imageUrl,
    required super.category,
    required super.type,
    required super.details,
    required super.location,
    super.latitude,
    super.longitude,
    super.audioUrl,
    super.videoUrl,
  });

  factory CulturalItemModel.fromJson(Map<String, dynamic> json) {
    return CulturalItemModel(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      description: json['description'] as String,
      imageUrl: json['imageUrl'] as String,
      category: json['category'] as String,
      type: CulturalItemType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => CulturalItemType.dance,
      ),
      details: List<String>.from(json['details'] as Iterable),
      location: json['location'] as String,
      latitude: json['latitude'] != null ? (json['latitude'] as num).toDouble() : null,
      longitude: json['longitude'] != null ? (json['longitude'] as num).toDouble() : null,
      audioUrl: json['audioUrl'] as String?,
      videoUrl: json['videoUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'description': description,
      'imageUrl': imageUrl,
      'category': category,
      'type': type.name,
      'details': details,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'audioUrl': audioUrl,
      'videoUrl': videoUrl,
    };
  }
}
