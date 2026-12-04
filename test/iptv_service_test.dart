import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:livestream_app/iptv_service.dart';

void main() {
  test('catalog only returns secure HLS streams and excludes NSFW channels', () async {
    final client = MockClient((request) async {
      final body = switch (request.url.path) {
        '/api/channels.json' => [
            {'id': 'Good.us', 'name': 'Good TV', 'country': 'US', 'categories': ['news'], 'is_nsfw': false},
            {'id': 'Adult.us', 'name': 'Adult TV', 'country': 'US', 'categories': ['xxx'], 'is_nsfw': true},
            {'id': 'HttpOnly.us', 'name': 'HTTP Only', 'country': 'US', 'categories': [], 'is_nsfw': false},
            {'id': 'Geo.us', 'name': 'Geo TV', 'country': 'US', 'categories': [], 'is_nsfw': false},
          ],
        '/api/streams.json' => [
            {'channel': 'Good.us', 'url': 'http://example.test/live.m3u8'},
            {'channel': 'Good.us', 'url': 'https://example.test/live.mpd'},
            {'channel': 'Good.us', 'url': 'https://example.test/live.m3u8'},
            {'channel': 'Adult.us', 'url': 'https://example.test/adult.m3u8'},
            {'channel': 'HttpOnly.us', 'url': 'http://example.test/only.m3u8'},
            {'channel': 'Geo.us', 'url': 'https://example.test/geo.m3u8', 'labels': ['Geo-blocked']},
          ],
        '/api/logos.json' => [],
        '/api/categories.json' => [
            {'id': 'news', 'name': 'News'},
          ],
        _ => throw StateError('Unexpected API endpoint: ${request.url}'),
      };
      return http.Response(jsonEncode(body), 200);
    });

    final channels = await IptvService(client: client).fetchChannels();

    expect(channels, hasLength(1));
    expect(channels.single.name, 'Good TV');
    expect(channels.single.category, 'News');
    expect(channels.single.streamUrl, 'https://example.test/live.m3u8');
  });
}
