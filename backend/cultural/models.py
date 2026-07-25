from django.db import models

class CulturalItem(models.Model):
    DANCE = 'dance'
    LEGEND = 'legend'
    CUSTOM = 'custom'
    
    TYPE_CHOICES = [
        (DANCE, 'Dance'),
        (LEGEND, 'Legend'),
        (CUSTOM, 'Custom'),
    ]

    id = models.CharField(max_length=100, primary_key=True)
    title = models.CharField(max_length=200)
    subtitle = models.CharField(max_length=200)
    description = models.TextField()
    image_url = models.URLField(max_length=500)
    audio_url = models.URLField(max_length=500, null=True, blank=True)
    video_url = models.URLField(max_length=500, null=True, blank=True)
    category = models.CharField(max_length=100)
    type = models.CharField(max_length=20, choices=TYPE_CHOICES, default=DANCE)
    details = models.JSONField(default=list)  # list of strings
    location = models.CharField(max_length=250)
    latitude = models.FloatField(null=True, blank=True)
    longitude = models.FloatField(null=True, blank=True)

    def __str__(self):
        return f"{self.title} ({self.category})"


class TimelineEvent(models.Model):
    LINE = 'line'
    BAR = 'bar'
    AREA = 'area'

    CHART_TYPE_CHOICES = [
        (LINE, 'Line'),
        (BAR, 'Bar'),
        (AREA, 'Area'),
    ]

    id = models.CharField(max_length=100, primary_key=True)
    year = models.CharField(max_length=20)
    title = models.CharField(max_length=200)
    description = models.TextField()
    chart_type = models.CharField(max_length=20, choices=CHART_TYPE_CHOICES, default=BAR)
    chart_data = models.JSONField(default=list)  # list of floats
    historical_context = models.TextField()

    def __str__(self):
        return f"{self.year}: {self.title}"
