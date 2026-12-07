import 'package:easy_deal/core/utils/location_launcher.dart';
import 'package:easy_deal/main_imports.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:map_launcher/map_launcher.dart';

class UnitLocation extends StatefulWidget {
  const UnitLocation({super.key, this.location, this.title});

  /// قيمة `location` كما جاءت من الـ API: رابط خرائط زي
  /// `https://maps.app.goo.gl/...` أو إحداثيات `lat,lng` أو عنوان نصّي.
  final String? location;

  /// الاسم اللي يظهر على الماركر (اسم المدينة مثلًا).
  final String? title;

  @override
  State<UnitLocation> createState() => _UnitLocationState();
}

class _UnitLocationState extends State<UnitLocation> {
  /// مش `late`: الضغط ممكن يحصل قبل ما التحميل يخلص،
  /// والقائمة ممكن ترجع فاضية لو مفيش تطبيق خرائط متثبّت.
  List<AvailableMap> availableMaps = const [];

  @override
  void initState() {
    super.initState();
    initMap();
  }

  Future<void> initMap() async {
    try {
      final maps = await MapLauncher.installedMaps;
      if (!mounted) return;
      setState(() => availableMaps = maps);
    } catch (_) {
      // مفيش تطبيق خرائط — الزرار يفضل غير فعّال بدل ما يرمي استثناء
    }
  }

  /// يطلع (lat, lng) من نص زي "30.0444,31.2357" أو من رابط فيه الإحداثيات.
  ({double lat, double lng})? _parseCoords(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final matches = RegExp(r'-?\d+\.?\d*').allMatches(raw).toList();
    if (matches.length < 2) return null;
    final lat = double.tryParse(matches[0].group(0)!);
    final lng = double.tryParse(matches[1].group(0)!);
    if (lat == null || lng == null) return null;
    if (lat.abs() > 90 || lng.abs() > 180) return null;
    return (lat: lat, lng: lng);
  }

  Future<void> _openMap() async {
    final raw = widget.location?.trim() ?? '';
    if (raw.isEmpty) {
      _showMessage(LangKeys.notAvailable.tr());
      return;
    }

    // روابط خرائط جوجل المختصرة (maps.app.goo.gl) مالهاش إحداثيات جوه النص،
    // وMapLauncher مش بيعرف يفتحها — فبنفتح الرابط زي ما هو في المتصفح/التطبيق.
    final uri = Uri.tryParse(raw);
    final isUrl = uri != null &&
        uri.hasScheme &&
        (uri.scheme == 'http' || uri.scheme == 'https');

    if (!isUrl) {
      final coords = _parseCoords(raw);
      if (coords != null && availableMaps.isNotEmpty) {
        try {
          await availableMaps.first.showMarker(
            coords: Coords(coords.lat, coords.lng),
            title: widget.title ?? '',
          );
          return;
        } catch (_) {
          // فشل فتح تطبيق الخرائط — بنكمل ونحاول نفتح جوجل ماب بالرابط.
        }
      }
    }

    // رابط، أو إحداثيات مفيش لها تطبيق خرائط، أو عنوان نصّي:
    // openLocationInMaps بيفتح الرابط مباشرة أو بيدوّر على العنوان في جوجل ماب.
    final opened = await openLocationInMaps(raw);
    if (!opened) {
      _showMessage(LangKeys.cannotOpenLocation.tr());
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _openMap,
      child: SvgPicture.asset(SvgImages.map),
    );
  }
}
