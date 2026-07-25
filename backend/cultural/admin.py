from django.contrib import admin
from .models import CulturalItem, TimelineEvent

@admin.register(CulturalItem)
class CulturalItemAdmin(admin.ModelAdmin):
    list_display = ('title', 'category', 'type', 'location', 'latitude', 'longitude', 'has_audio')
    list_filter = ('category', 'type')
    search_fields = ('title', 'description', 'location')
    ordering = ('category', 'title')

    fieldsets = (
        ('Información Básica', {
            'fields': ('id', 'title', 'subtitle', 'category', 'type', 'description')
        }),
        ('Geolocalización', {
            'fields': ('location', 'latitude', 'longitude'),
            'description': 'Coordenadas geográficas para renderizado dinámico en el mapa interactivo.'
        }),
        ('Multimedia', {
            'fields': ('image_url', 'audio_url'),
            'description': 'Direcciones URL para las imágenes de la galería y audioguías.'
        }),
        ('Detalles Adicionales', {
            'fields': ('details',),
            'description': 'Matriz JSON que contiene los datos en formato lista (por ejemplo: "Origen: ...").'
        }),
    )

    @admin.display(boolean=True, description='Tiene Audio')
    def has_audio(self, obj):
        return bool(obj.audio_url)


@admin.register(TimelineEvent)
class TimelineEventAdmin(admin.ModelAdmin):
    list_display = ('year', 'title', 'chart_type')
    search_fields = ('year', 'title', 'description', 'historical_context')
    ordering = ('year',)

    fieldsets = (
        ('Información del Suceso', {
            'fields': ('id', 'year', 'title', 'description')
        }),
        ('Contexto Ampliado', {
            'fields': ('historical_context',)
        }),
        ('Gráficos de Actividad', {
            'fields': ('chart_type', 'chart_data'),
            'description': 'Tipo de gráfico de actividad histórica (línea, barra, área) y matriz JSON de datos numéricos.'
        }),
    )
