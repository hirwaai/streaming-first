import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

@JS('StreamHubHls.mount')
external void _mountHls(JSString elementId, JSString url);

@JS('StreamHubHls.unmount')
external void _unmountHls(JSString elementId);

class HlsVideo extends StatefulWidget {
  const HlsVideo({super.key, required this.url});

  final String url;

  @override
  State<HlsVideo> createState() => _HlsVideoState();
}

class _HlsVideoState extends State<HlsVideo> {
  static int _nextId = 0;

  late final String _elementId;
  late final String _viewType;

  @override
  void initState() {
    super.initState();
    _elementId = 'streamhub-hls-${_nextId++}';
    _viewType = 'streamhub-hls-view-$_elementId';
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      return web.HTMLVideoElement()
        ..id = _elementId
        ..controls = true
        ..autoplay = false
        ..crossOrigin = 'anonymous'
        ..setAttribute('playsinline', '')
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.objectFit = 'contain'
        ..style.backgroundColor = '#000000';
    });
    _scheduleMount();
  }

  @override
  void didUpdateWidget(covariant HlsVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _unmountHls(_elementId.toJS);
      _scheduleMount();
    }
  }

  void _scheduleMount() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _mountHls(_elementId.toJS, widget.url.toJS);
      }
    });
  }

  @override
  void dispose() {
    _unmountHls(_elementId.toJS);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HtmlElementView(viewType: _viewType);
}
