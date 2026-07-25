import '../../domain/entities/timeline_event.dart';

class TimelineEventModel extends TimelineEvent {
  const TimelineEventModel({
    required super.id,
    required super.year,
    required super.title,
    required super.description,
    required super.chartType,
    required super.chartData,
    required super.historicalContext,
  });

  factory TimelineEventModel.fromJson(Map<String, dynamic> json) {
    return TimelineEventModel(
      id: json['id'] as String,
      year: json['year'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      chartType: TimelineChartType.values.firstWhere(
        (e) => e.name == json['chartType'],
        orElse: () => TimelineChartType.bar,
      ),
      chartData: List<double>.from(
        (json['chartData'] as List).map((x) => (x as num).toDouble()),
      ),
      historicalContext: json['historicalContext'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'year': year,
      'title': title,
      'description': description,
      'chartType': chartType.name,
      'chartData': chartData,
      'historicalContext': historicalContext,
    };
  }
}
