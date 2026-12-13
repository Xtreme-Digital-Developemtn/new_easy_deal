import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:easy_deal/core/shared_widgets/unit_gallery_dialog.dart';
import 'package:easy_deal/features/request_details/data/config/media_item.dart';
import 'package:easy_deal/features/request_details/data/models/request_details_model.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/request_section.dart';

import '../../../../../main_imports.dart';

/// معرض الوسائط: الصورة الرئيسية (صورة أو فيديو حسب media.type)،
/// صور المعرض، وصورة الماستر بلان.
/// القسم بيظهر لو واحد منهم على الأقل موجود.
class MediaGallerySection extends StatelessWidget {
  const MediaGallerySection({super.key, this.data});

  final Data? data;

  static List<_MediaGroup> _groups(Data? data) => [
        _MediaGroup(LangKeys.mainImage, MediaItem.parseList(data?.mainImageRaw)),
        _MediaGroup(LangKeys.galleryImages, MediaItem.parseList(data?.gallery)),
        _MediaGroup(LangKeys.masterPlanImage,
            MediaItem.parseList(data?.unitInMasterPlanImage)),
      ].where((group) => group.items.isNotEmpty).toList();

  static bool hasData(Data? data) => _groups(data).isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final groups = _groups(data);
    if (groups.isEmpty) return const SizedBox.shrink();

    return RequestSection(
      title: LangKeys.mediaGallery.tr(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xffD8E1FF)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < groups.length; i++) ...[
              if (i != 0) const SizedBox(height: 14),
              _MediaGroupView(group: groups[i]),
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

  final _MediaGroup group;

  Future<void> _open(BuildContext context, MediaItem item) async {
    if (item.isVideo) {
      // مفيش مشغّل فيديو في التطبيق فبنفتحه في تطبيق خارجي
      final uri = Uri.tryParse(item.url);
      var opened = false;
      if (uri != null) {
        try {
          opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
        } catch (_) {}
      }
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(LangKeys.somethingWentWrong.tr())),
        );
      }
      return;
    }
    // معاينة الصور بتبدأ من الصورة اللي اتضغطت
    final images = group.items.where((e) => !e.isVideo).map((e) => e.url).toList();
    final start = images.indexOf(item.url);
    final ordered = [...images.sublist(start), ...images.sublist(0, start)];
    await showUnitGalleryDialog(context, ordered);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          group.items.length > 1
              ? '${group.titleKey.tr()} (${group.items.length})'
              : group.titleKey.tr(),
          style: const TextStyle(fontSize: 13, color: Color(0xff888888)),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 90,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: group.items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final item = group.items[index];
              return InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _open(context, item),
                child: item.isVideo
                    ? Container(
                        width: 90,
                        decoration: BoxDecoration(
                          color: const Color(0xff202477).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.play_circle_fill_rounded,
                          size: 36,
                          color: Color(0xff202477),
                        ),
                      )
                    : CustomNetWorkImage(
                        width: 90,
                        height: 90,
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
