from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import CulturalItemViewSet, TimelineEventViewSet

router = DefaultRouter()
router.register(r'cultural-items', CulturalItemViewSet, basename='cultural-item')
router.register(r'timeline-events', TimelineEventViewSet, basename='timeline-event')

urlpatterns = [
    path('', include(router.urls)),
]
