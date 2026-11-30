import 'package:easy_deal/lang/lang_keys.dart';

/// فيديو واحد في دليل الاستخدام.
///
/// العنوان مفتاح ترجمة (مش نص جاهز) عشان القسم يشتغل بالعربي
/// والإنجليزي من غير أي تغيير في الكود.
class GuideVideoModel {
  const GuideVideoModel({
    required this.titleKey,
    required this.videoUrl,
  });

  final String titleKey;
  final String videoUrl;

  /// معرّف الفيديو على يوتيوب، من أي صيغة لينك:
  /// `watch?v=ID` / `youtu.be/ID` / `shorts/ID` / `embed/ID`.
  /// بيرجّع `null` لو اللينك مش مفهوم، فالكارت يعرض صورة بديلة
  /// بدل ما يحاول يجيب صورة بمعرّف غلط.
  String? get youtubeId {
    final uri = Uri.tryParse(videoUrl);
    if (uri == null) return null;

    final fromQuery = uri.queryParameters['v'];
    if (fromQuery != null && fromQuery.isNotEmpty) return fromQuery;

    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return null;

    // youtu.be/ID
    if (uri.host.contains('youtu.be')) return segments.first;

    // youtube.com/shorts/ID أو /embed/ID أو /live/ID
    const prefixes = {'shorts', 'embed', 'live', 'v'};
    if (segments.length >= 2 && prefixes.contains(segments.first)) {
      return segments[1];
    }
    return null;
  }

  /// صورة الفيديو من يوتيوب. `hqdefault` موجودة لكل الفيديوهات،
  /// على عكس `maxresdefault` اللي بترجع 404 لفيديوهات كتير.
  String? get thumbnailUrl {
    final id = youtubeId;
    if (id == null) return null;
    return 'https://img.youtube.com/vi/$id/hqdefault.jpg';
  }
}

/// فيديوهات دليل الاستخدام بالترتيب اللي بتظهر بيه في الشاشة.
const List<GuideVideoModel> kGuideVideos = [
  GuideVideoModel(
    titleKey: LangKeys.guideVideo1Title,
    videoUrl: 'https://www.youtube.com/watch?v=xCLR_0igCrI',
  ),
  GuideVideoModel(
    titleKey: LangKeys.guideVideo2Title,
    videoUrl: 'https://www.youtube.com/watch?v=lm_B0T_QUeE',
  ),
  GuideVideoModel(
    titleKey: LangKeys.guideVideo3Title,
    videoUrl: 'https://www.youtube.com/watch?v=JVR6PNuc-0k',
  ),
  GuideVideoModel(
    titleKey: LangKeys.guideVideo4Title,
    videoUrl: 'https://www.youtube.com/watch?v=Fs0MykRXTEU',
  ),
  GuideVideoModel(
    titleKey: LangKeys.guideVideo5Title,
    videoUrl: 'https://www.youtube.com/watch?v=Cvu1RzhqF28',
  ),
];
