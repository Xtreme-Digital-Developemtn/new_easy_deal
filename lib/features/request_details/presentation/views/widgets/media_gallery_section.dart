import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/shared_widgets/unit_gallery_dialog.dart';
import '../../../../../main_imports.dart';
import '../../../data/config/media_item.dart';
import '../../../data/models/request_details_model.dart';
import '../../config/open_external_link.dart';
import '../../config/request_details_style.dart';
import 'request_section.dart';

/// معرض الوسائط: الصورة الرئيسية (صورة أو فيديو حسب media.type)،
/// صور المعرض، وصورة الماستر بلان.
/// القسم بيظهر لو واحد منهم على الأقل موجود.
class MediaGallerySection extends StatelessWidget {
  const MediaGallerySection({super.key, this.data});

  final Data? data;

  static List<_MediaGroup> _groups(Data? data) => [
    _MediaGroup(LangKeys.mainImage, MediaItem.parseList(data?.mainImageRaw)),
    _MediaGroup(LangKeys.galleryImages, MediaItem.parseList(data?.gallery)),
    _MediaGroup(
      LangKeys.masterPlanImage,
      MediaItem.parseList(data?.unitInMasterPlanImage),
    ),
  ].where((group) => group.items.isNotEmpty).toList();

  static bool hasData(Data? data) => _groups(data).isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final groups = _groups(data);
    if (groups.isEmpty) return const SizedBox.shrink();

    return RequestSection(
      title: LangKeys.mediaGallery.tr(),
      child: InfoCardFrame(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, group) in groups.indexed) ...[
              if (i != 0) const SizedBox(height: 14),
              _MediaGroupView(group: group),
            ],
          ],
        ),
      ),
    );
  }
}

class _MediaGroup {
  const _MediaGroup(this.titleKey, this.items);

  final String titleKey;
  final List<MediaItem> items;
}

class _MediaGroupView extends StatelessWidget {
  const _MediaGroupView({required this.group});

  static const double _size = 90;

  final _MediaGroup group;

  Future<void> _open(BuildContext context, MediaItem item) async {
    if (item.isVideo) {
      // مفيش مشغّل فيديو في التطبيق فبنفتحه في تطبيق خارجي
      await openExternalLink(
        context,
        Uri.tryParse(item.url),
        errorKey: LangKeys.somethingWentWrong,
      );
      return;
    }
    // معاينة الصور بتبدأ من الصورة اللي اتضغطت
    final images = [
      for (final e in group.items)
        if (!e.isVideo) e.url,
    ];
    final start = images.indexOf(item.url);
    await showUnitGalleryDialog(context, [
      ...images.sublist(start),
      ...images.sublist(0, start),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final title = group.titleKey.tr();
    final count = group.items.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          count > 1 ? '$title ($count)' : title,
          style: RequestDetailsStyles.rowLabel,
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: _size,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: count,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final item = group.items[index];
              return InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _open(context, item),
                child: item.isVideo
                    ? const _VideoThumbnail(size: _size)
                    : CustomNetWorkImage(
                        width: _size,
                        height: _size,
                        fit: BoxFit.cover,
                        imageUrl: item.url,
                        raduis: 8,
                      ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _VideoThumbnail extends StatelessWidget {
  const _VideoThumbnail({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      decoration: BoxDecoration(
        color: RequestDetailsColors.navy.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.play_circle_fill_rounded,
        size: 36,
        color: RequestDetailsColors.navy,
      ),
    );
  }
}
