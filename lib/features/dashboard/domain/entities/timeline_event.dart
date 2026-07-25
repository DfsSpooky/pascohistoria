enum TimelineChartType { line, bar, area }

class TimelineEvent {
  final String id;
  final String year;
  final String title;
  final String description;
  final TimelineChartType chartType;
  final List<double> chartData;
  
  // Detailed historical breakdown for timeline click details
  final String historicalContext;

  const TimelineEvent({
    required this.id,
    required this.year,
    required this.title,
    required this.description,
    required this.chartType,
    required this.chartData,
    required this.historicalContext,
  });
}
