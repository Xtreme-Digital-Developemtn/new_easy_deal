import '../../../../core/app_services/remote_services/end_points.dart';

/// عنصر واحد في معرض الوسائط (صورة أو فيديو).
///
/// الـAPI بيرجّع الوسائط بأكتر من شكل:
/// - رابط نصي: `"uploads/a.jpg"` أو `"https://.../a.mp4"`
/// - object: `{"url": "...", "type": "image" | "video"}`
/// - object جواه media: `{"media": {"url": "...", "type": "video"}}`
/// النوع بيتحدد من `media.type`، ولو مش موجود من امتداد الملف.
class MediaItem {
  const MediaItem({required this.url, required this.isVideo});

  final String url;
  final bool isVideo;

  static const Set<String> _videoExtensions = {
    'mp4',
    'mov',
    'webm',
    'mkv',
    'avi',
    'm4v',
    '3gp',
  };

  /// بيرجّع `null` لو القيمة فاضية أو مفيهاش رابط
  static MediaItem? parse(dynamic value) {
    if (value == null) return null;

    if (value is Map) {
      final nested = value['media'];
      if (nested is Map) {
        final fromNested = parse(nested);
        if (fromNested != null) return fromNested;
      }
      final url = _text(
        value['url'] ??
            value['path'] ??
            value['src'] ??
            value['file'] ??
            value['link'],
      );
      if (url == null) return null;
      final type = _text(
        value['type'] ?? value['mediaType'] ?? value['media_type'],
      )?.toLowerCase();
      return MediaItem(
        url: resolveUrl(url),
        isVideo: type == null ? _looksLikeVideo(url) : type.contains('video'),
      );
    }

    final url = _text(value);
    if (url == null) return null;
    return MediaItem(url: resolveUrl(url), isVideo: _looksLikeVideo(url));
  }

  /// قائمة وسائط بعد استبعاد العناصر الفاضية
  static List<MediaItem> parseList(dynamic value) {
    if (value is! Iterable) {
      final single = parse(value);
      return single == null ? const [] : [single];
    }
    return value.map(parse).whereType<MediaItem>().toList();
  }

  /// المسارات النسبية بتتركّب على `imageBaseUrl` مع ظبط الشرطة بينهم
  static String resolveUrl(String url) {
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    var base = EndPoints.imageBaseUrl;
    if (base.endsWith('/')) base = base.substring(0, base.length - 1);
    return url.startsWith('/') ? '$base$url' : '$base/$url';
  }

  static bool _looksLikeVideo(String url) {
    final path = Uri.tryParse(url)?.path ?? url;
    final dot = path.lastIndexOf('.');
    if (dot < 0) return false;
    return _videoExtensions.contains(path.substring(dot + 1).toLowerCase());
  }

  static String? _text(dynamic value) {
    if (value == null || value is Map || value is Iterable) return null;
    final text = value.toString().trim();
    if (text.isEmpty || text == 'null') return null;
    return text;
  }
}
