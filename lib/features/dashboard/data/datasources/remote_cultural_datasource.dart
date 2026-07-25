import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cultural_item_model.dart';
import '../models/timeline_event_model.dart';

class RemoteCulturalDataSource {
  final http.Client client;
  final String baseUrl;

  RemoteCulturalDataSource({
    required this.client,
    this.baseUrl = 'http://127.0.0.1:8000/api', // Using 127.0.0.1 is more robust than localhost
  });

  Future<List<CulturalItemModel>> getCulturalItems() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/cultural-items/'),
        headers: {
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final rawBody = utf8.decode(response.bodyBytes);
        
        // Cache the raw JSON string safely
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('cached_cultural_items', rawBody);
        } catch (_) {
          // Ignore cache write errors to avoid breaking execution
        }

        final List<dynamic> jsonList = json.decode(rawBody) as List;
        return jsonList.map((json) => CulturalItemModel.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Server returned status ${response.statusCode}');
      }
    } catch (e) {
      // Offline fallback: try reading from SharedPreferences cache safely
      try {
        final prefs = await SharedPreferences.getInstance();
        final cachedData = prefs.getString('cached_cultural_items');
        
        if (cachedData != null && cachedData.isNotEmpty) {
          final List<dynamic> jsonList = json.decode(cachedData) as List;
          return jsonList.map((json) => CulturalItemModel.fromJson(json as Map<String, dynamic>)).toList();
        }
      } catch (_) {
        // Ignore cache read errors to let the original error bubble up
      }
      
      // Rethrow with the detailed original error message
      throw Exception('Sin conexión al servidor y sin caché local disponible. Detalles: $e');
    }
  }

  Future<List<TimelineEventModel>> getTimelineEvents() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/timeline-events/'),
        headers: {
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final rawBody = utf8.decode(response.bodyBytes);

        // Cache the raw JSON string safely
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('cached_timeline_events', rawBody);
        } catch (_) {
          // Ignore cache write errors to avoid breaking execution
        }

        final List<dynamic> jsonList = json.decode(rawBody) as List;
        return jsonList.map((json) => TimelineEventModel.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Server returned status ${response.statusCode}');
      }
    } catch (e) {
      // Offline fallback: try reading from SharedPreferences cache safely
      try {
        final prefs = await SharedPreferences.getInstance();
        final cachedData = prefs.getString('cached_timeline_events');
        
        if (cachedData != null && cachedData.isNotEmpty) {
          final List<dynamic> jsonList = json.decode(cachedData) as List;
          return jsonList.map((json) => TimelineEventModel.fromJson(json as Map<String, dynamic>)).toList();
        }
      } catch (_) {
        // Ignore cache read errors to let the original error bubble up
      }

      // Rethrow with the detailed original error message
      throw Exception('Sin conexión al servidor y sin caché local disponible. Detalles: $e');
    }
  }
}
