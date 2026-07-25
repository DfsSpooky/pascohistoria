from rest_framework import serializers
from .models import CulturalItem, TimelineEvent

class CulturalItemSerializer(serializers.ModelSerializer):
    imageUrl = serializers.URLField(source='image_url')
    audioUrl = serializers.URLField(source='audio_url', required=False, allow_null=True)
    videoUrl = serializers.URLField(source='video_url', required=False, allow_null=True)
    
    class Meta:
        model = CulturalItem
        fields = [
            'id', 'title', 'subtitle', 'description', 
            'imageUrl', 'audioUrl', 'videoUrl', 'category', 'type', 'details', 
            'location', 'latitude', 'longitude'
        ]


class TimelineEventSerializer(serializers.ModelSerializer):
    chartType = serializers.CharField(source='chart_type')
    chartData = serializers.ListField(child=serializers.FloatField(), source='chart_data')
    historicalContext = serializers.CharField(source='historical_context')

    class Meta:
        model = TimelineEvent
        fields = [
            'id', 'year', 'title', 'description', 
            'chartType', 'chartData', 'historicalContext'
        ]
