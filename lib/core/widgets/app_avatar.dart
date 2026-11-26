import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../network/api_endpoints.dart';
import '../theme/app_colors.dart';

class AppAvatar extends StatefulWidget {
  const AppAvatar({
    super.key,
    this.imageUrl,
    required this.fallbackText,
    this.radius = 20,
  });

  final String? imageUrl;
  final String fallbackText;
  final double radius;

  /// The backend sometimes returns a bare path (e.g.
  /// `/profiles/{id}/avatar_....jpg`) instead of a full URL — verified live,
  /// this crashes `NetworkImage` with "No host specified in URI" since it
  /// requires an absolute URI. Resolve it against the API host when it has
  /// no scheme of its own.
  static String? resolveUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    final uri = Uri.tryParse(url);
    if (uri != null && uri.hasScheme) return url;
    return url.startsWith('/')
        ? '${ApiEndpoints.baseUrl}$url'
        : '${ApiEndpoints.baseUrl}/$url';
  }

  @override
  State<AppAvatar> createState() => _AppAvatarState();
}

class _AppAvatarState extends State<AppAvatar> {
  // Once a given URL fails to load, stop retrying it for the lifetime of
  // this widget instance and fall back to the initials instead of leaving
  // a broken image / repeatedly re-throwing on rebuild.
  bool _loadFailed = false;

  @override
  void didUpdateWidget(covariant AppAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) _loadFailed = false;
  }

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = AppAvatar.resolveUrl(widget.imageUrl);
    final hasImage = resolvedUrl != null && !_loadFailed;
    return CircleAvatar(
      radius: widget.radius,
      backgroundColor: AppColors.primary.withValues(alpha: 0.15),
      backgroundImage: hasImage ? NetworkImage(resolvedUrl) : null,
      onBackgroundImageError: hasImage
          ? (error, stackTrace) {
              if (kDebugMode) debugPrint('AppAvatar load failed: $error');
              if (mounted) setState(() => _loadFailed = true);
            }
          : null,
      child: hasImage
          ? null
          : Text(
              widget.fallbackText.isNotEmpty
                  ? widget.fallbackText[0].toUpperCase()
                  : '?',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
                fontSize: widget.radius * 0.8,
              ),
            ),
    );
  }
}
