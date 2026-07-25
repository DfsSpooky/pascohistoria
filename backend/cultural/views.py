from rest_framework import viewsets
from rest_framework.response import Response
from .models import CulturalItem, TimelineEvent
from .serializers import CulturalItemSerializer, TimelineEventSerializer

class CulturalItemViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = CulturalItem.objects.all()
    serializer_class = CulturalItemSerializer

    def get_queryset(self):
        queryset = CulturalItem.objects.all()
        item_type = self.request.query_params.get('type')
        if item_type:
            queryset = queryset.filter(type=item_type)
        return queryset


class TimelineEventViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = TimelineEvent.objects.all().order_by('year')
    serializer_class = TimelineEventSerializer
