import 'dart:convert';

import 'package:http/http.dart' as http;

/// Modèle simple pour représenter une musique YouTube.
class YoutubeTrack {
  final String id;
  final String title;
  final String thumbnailUrl;

  YoutubeTrack({
    required this.id,
    required this.title,
    required this.thumbnailUrl,
  });
}

/// Service pour interroger l'API YouTube Data v3 (catégorie Music).
class YoutubeMusicService {
  // TODO: remplace par ta vraie clé API YouTube Data v3
  static const String _apiKey = 'AIzaSyBH-bYXa4Dcc0X8DAibmf5_hw1H23mYYHQ';
  static const String _baseUrl = 'https://www.googleapis.com/youtube/v3';

  /// Récupère les vidéos les plus populaires dans la catégorie Musique.
  Future<List<YoutubeTrack>> fetchPopular({int maxResults = 20}) async {
    final uri = Uri.parse(
      '$_baseUrl/videos'
      '?part=snippet'
      '&chart=mostPopular'
      '&videoCategoryId=10' // 10 = Music
      '&maxResults=$maxResults'
      '&key=$_apiKey',
    );

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception(
    'YouTube popular request failed: ${response.statusCode} - ${response.body}',
  );
}

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = data['items'] as List<dynamic>? ?? [];

    return items.map<YoutubeTrack>((item) {
      final snippet = item['snippet'] as Map<String, dynamic>;
      final thumbnails = snippet['thumbnails'] as Map<String, dynamic>;
      final dynamic high = thumbnails['high'] ?? thumbnails.values.first;
      return YoutubeTrack(
        id: item['id'] as String,
        title: snippet['title'] as String,
        thumbnailUrl: (high as Map<String, dynamic>)['url'] as String,
      );
    }).toList();
  }

  /// Recherche des vidéos de musique par mot-clé.
  Future<List<YoutubeTrack>> search(String query, {int maxResults = 20}) async {
    if (query.trim().isEmpty) {
      return fetchPopular(maxResults: maxResults);
    }

    final uri = Uri.parse(
      '$_baseUrl/search'
      '?part=snippet'
      '&type=video'
      '&videoCategoryId=10' // 10 = Music
      '&maxResults=$maxResults'
      '&q=${Uri.encodeQueryComponent(query)}'
      '&key=$_apiKey',
    );

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('YouTube search failed: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = data['items'] as List<dynamic>? ?? [];

    return items.map<YoutubeTrack>((item) {
      final id = item['id'] as Map<String, dynamic>;
      final snippet = item['snippet'] as Map<String, dynamic>;
      final thumbnails = snippet['thumbnails'] as Map<String, dynamic>;
      final dynamic high = thumbnails['high'] ?? thumbnails.values.first;
      return YoutubeTrack(
        id: id['videoId'] as String,
        title: snippet['title'] as String,
        thumbnailUrl: (high as Map<String, dynamic>)['url'] as String,
      );
    }).toList();
  }
}

