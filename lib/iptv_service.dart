import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

class IptvService {
  IptvService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _apiBase = 'https://iptv-org.github.io/api';

  Future<List<Channel>> fetchChannels({int limit = 120}) async {
    final responses = await Future.wait([
      _getJson('$_apiBase/channels.json'),
      _getJson('$_apiBase/streams.json'),
      _getJson('$_apiBase/logos.json'),
      _getJson('$_apiBase/categories.json'),
    ]);

    final channelsJson = responses[0] as List<dynamic>;
    final streamsJson = responses[1] as List<dynamic>;
    final logosJson = responses[2] as List<dynamic>;
    final categoriesJson = responses[3] as List<dynamic>;

    final categoryNames = <String, String>{};
    for (final item in categoriesJson) {
      final id = item['id'] as String?;
      final name = item['name'] as String?;
      if (id != null && name != null) {
        categoryNames[id] = name;
      }
    }

    final streamsByChannel = <String, Map<String, dynamic>>{};
    for (final item in streamsJson) {
      final channelId = item['channel'] as String?;
      final url = item['url'] as String?;
      if (channelId == null || url == null || url.isEmpty) continue;

      final parsedUrl = Uri.tryParse(url);
      if (parsedUrl == null ||
          parsedUrl.scheme != 'https' ||
          !parsedUrl.path.toLowerCase().endsWith('.m3u8')) {
        continue;
      }

      final labels = (item['labels'] as List<dynamic>? ?? const [])
          .map((label) => label.toString())
          .toSet();
      if (labels.contains('Geo-blocked')) continue;

      streamsByChannel.putIfAbsent(channelId, () => item);
    }

    final logosByChannel = <String, String>{};
    for (final item in logosJson) {
      final channelId = item['channel'] as String?;
      final url = item['url'] as String?;
      final inUse = item['in_use'] == true;
      if (channelId != null && url != null && inUse) {
        logosByChannel.putIfAbsent(channelId, () => url);
      }
    }

    final channels = <Channel>[];
    for (final item in channelsJson) {
      final id = item['id'] as String?;
      if (id == null || item['is_nsfw'] == true) continue;

      final stream = streamsByChannel[id];
      if (stream == null) continue;

      final categoryIds = (item['categories'] as List<dynamic>? ?? const [])
          .map((category) => category.toString())
          .toList();
      final category = categoryIds.isEmpty
          ? 'General'
          : (categoryNames[categoryIds.first] ?? 'General');

      final name = item['name'] as String?;
      final streamTitle = stream['title'] as String?;
      if (name == null) continue;

      channels.add(
        Channel(
          id: channels.length + 1,
          name: name,
          category: category,
          status: 'Live',
          description: streamTitle ?? 'Chaîne diffusée en direct',
          tagline: 'Flux public fourni par iptv-org',
          color: _colorForCategory(category),
          schedule: const [],
          logoUrl: logosByChannel[id],
          streamUrl: stream['url'] as String?,
          country: item['country'] as String?,
        ),
      );

      if (channels.length >= limit) break;
    }

    return channels;
  }

  Future<dynamic> _getJson(String url) async {
    final response = await _client.get(Uri.parse(url));
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode} while loading $url');
    }
    return jsonDecode(response.body);
  }

  int _colorForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'news':
        return 0xFF10B981;
      case 'sports':
        return 0xFF2563EB;
      case 'music':
        return 0xFFEC4899;
      case 'movies':
      case 'series':
        return 0xFF7C3AED;
      case 'kids':
      case 'family':
        return 0xFFF59E0B;
      default:
        return 0xFF64748B;
    }
  }
}
