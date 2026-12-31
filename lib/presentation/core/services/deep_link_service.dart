import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import '../constant/routes_values.dart';

class DeepLinkService {
  final GlobalKey<NavigatorState> navigatorKey;
  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;

  DeepLinkService({required this.navigatorKey}) {
    _appLinks = AppLinks();
    _linkSubscription = _appLinks.uriLinkStream.listen(_handleUri);
  }

  void _handleUri(Uri uri) {
    debugPrint('URI: $uri');
    if (uri.pathSegments.contains('product')) {
      final id = uri.queryParameters['id'];
      if (id != null && id.isNotEmpty) {
        navigatorKey.currentState?.pushNamed(uri.path, arguments: id);
      }
      return;
    }

    if (uri.path == RoutesValues.githubDetail ||
        uri.pathSegments.contains('github-detail')) {
      final idx = uri.pathSegments.indexOf('github-detail');
      final username = uri.queryParameters['username'] ??
          (idx >= 0 && idx + 1 < uri.pathSegments.length
              ? uri.pathSegments[idx + 1]
              : null);
      if (username != null && username.isNotEmpty) {
        navigatorKey.currentState
            ?.pushNamed(RoutesValues.githubDetail, arguments: username);
      }
      return;
    }

    navigatorKey.currentState?.pushNamed(uri.path);
  }

  void dispose() {
    _linkSubscription?.cancel();
  }
}
