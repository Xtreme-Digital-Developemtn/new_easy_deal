
import 'package:easy_deal/core/utils/app_consts/session_cache.dart';
import 'package:easy_deal/features/unit_details/data/models/unit_details_model.dart';

import '../../../../core/utils/params/unit_inquiry_parms.dart';
import '../../../../main_imports.dart';
 import '../../data/repos/unit_details_repo.dart';
import 'unit_details_states.dart';

class UnitDetailsCubit extends Cubit<UnitDetailsStates> {
  UnitDetailsCubit(this.unitDetailsRepo) : super(UnitDetailsInitState());

  UnitDetailsRepo? unitDetailsRepo;

  static UnitDetailsCubit get(context) => BlocProvider.of(context);


  UnitDetailsModel? unitDetailsModel;

  /// `advertiserId` بتاع الإعلان اللي المستخدم فتح الوحدة منه (بيتبعت من
  /// قائمة الإعلانات). `null` لو الوحدة اتفتحت من مكان مش إعلان معيّن.
  dynamic currentAdvertiserId;

  /// الإعلان المفتوح (نفس currentAdvertiser() في الويب). الوحدة الواحدة ممكن
  /// يكون عليها أكتر من إعلان، فالاسم والتليفون والوصف لازم ييجوا من الإعلان
  /// ده مش من أول إعلان في القائمة. الترتيب:
  /// 1. لو فيه currentAdvertiserId: الإعلان اللي advertiserId بتاعه مساوي له.
  /// 2. لو الوحدة عليها إعلان واحد بس: هو.
  /// 3. غير كده: unitDetails.currentAdvertiser (السيرفر بيحدد أحدث إعلان).
  /// 4. لو مفيش إعلانات خالص: null.
  Map<String, dynamic>? get currentAdvertiser {
    final data = unitDetailsModel?.data;
    if (data == null) return null;
    final advertisers = (data.advertisers ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    if (currentAdvertiserId != null) {
      final wanted = currentAdvertiserId.toString().trim();
      for (final advertiser in advertisers) {
        if (advertiser['advertiserId']?.toString().trim() == wanted) {
          return advertiser;
        }
      }
    }

    if (advertisers.length == 1) return advertisers.first;

    final fromServer = data.raw?['currentAdvertiser'];
    if (fromServer is Map) return Map<String, dynamic>.from(fromServer);

    return null;
  }

  static String? _text(dynamic value) {
    final text = value?.toString().trim();
    return (text == null || text.isEmpty || text == 'null') ? null : text;
  }

  /// بيانات بروكر الوحدة الخام (fullName / name / image / phone)
  Map<String, dynamic>? get _brokerRaw {
    final broker = unitDetailsModel?.data?.raw?['broker'];
    return broker is Map ? Map<String, dynamic>.from(broker) : null;
  }

  /// `true` لو الوحدة عليها بروكر (broker.id موجود)
  bool get _hasBroker =>
      _text(_brokerRaw?['id'] ?? unitDetailsModel?.data?.broker?.id) != null;

  dynamic _raw(String key) => unitDetailsModel?.data?.raw?[key];

  /// اسم الناشر (أول قيمة موجودة):
  /// advertiserFullName ← broker.fullName (لو broker.id موجود) ←
  /// developerName ← "Broker"
  String get publisherName =>
      _text(currentAdvertiser?['advertiserFullName']) ??
      (_hasBroker
          ? _text(_brokerRaw?['fullName'] ?? _brokerRaw?['name'])
          : null) ??
      _text(unitDetailsModel?.data?.developerName) ??
      'Broker';

  /// صورة الناشر (أول قيمة موجودة): صورة الناشر ← صورة الوسيط ←
  /// developerImage أو developerImageThumb. `null` = الصورة الافتراضية.
  String? get publisherImage =>
      _text(currentAdvertiser?['advertiserImage'] ??
          currentAdvertiser?['advertiserUserImage'] ??
          currentAdvertiser?['image']) ??
      _text(_brokerRaw?['image'] ??
          _brokerRaw?['userImage'] ??
          unitDetailsModel?.data?.brokerUserImage ??
          _raw('brokerUserImage')) ??
      _text(_raw('developerImage') ?? _raw('developerImageThumb'));

  /// اللقب تحت الاسم:
  /// - فيه ناشر: حسب advertiserRole (broker = مستشار عقاري أول،
  ///   developer = مطور عقاري، client = عميل).
  /// - مفيش ناشر: مستشار عقاري لو فيه broker.id، مطور عقاري لو فيه
  ///   developerName، وإلا عميل.
  String get publisherTitleKey {
    final advertiser = currentAdvertiser;
    if (advertiser != null) {
      switch (_text(advertiser['advertiserRole'])?.toLowerCase()) {
        case 'broker':
          return LangKeys.seniorRealEstateConsultant;
        case 'developer':
          return LangKeys.realEstateDeveloper;
        case 'client':
          return LangKeys.client;
      }
    }
    if (_hasBroker) return LangKeys.realEstateConsultant;
    if (_text(unitDetailsModel?.data?.developerName) != null) {
      return LangKeys.realEstateDeveloper;
    }
    return LangKeys.client;
  }

  /// التليفون (أول قيمة موجودة): advertiserPhone ← broker.phone ←
  /// developerPhone. فاضي = زراير الاتصال والواتساب مش بتظهر.
  String get contactPhone =>
      _text(currentAdvertiser?['advertiserPhone']) ??
      _text(_brokerRaw?['phone'] ?? unitDetailsModel?.data?.broker?.phone) ??
      _text(_raw('developerPhone')) ??
      '';

  /// الوصف (نفس getDisplayCaption() في الويب). `null` = يظهر "لا يوجد وصف".
  /// 1. الوحدة مالهاش إعلانات: مفيش وصف.
  /// 2. فيه إعلان مفتوح (currentAdvertiser): الوصف بتاعه حتى لو فاضي.
  /// 3. المستخدم الحالي developer: مفيش وصف.
  /// 4. المستخدم الحالي من ضمن الناشرين (advertiserId == user.id) وعنده
  ///    وصف: الوصف بتاعه.
  /// 5. غير كده: وصف أول إعلان في القائمة.
  String? get description {
    final advertisers = (unitDetailsModel?.data?.advertisers ?? const [])
        .whereType<Map>()
        .toList();
    if (advertisers.isEmpty) return null;

    final current = currentAdvertiser;
    if (current != null) return _text(current['caption']);

    if (SessionCache.role == 'developer') return null;

    final userId = SessionCache.userId?.toString();
    if (userId != null) {
      for (final advertiser in advertisers) {
        if (_text(advertiser['advertiserId']) == userId) {
          final caption = _text(advertiser['caption']);
          if (caption != null) return caption;
        }
      }
    }

    return _text(advertisers.first['caption']);
  }

  /// السعر في رأس الصفحة: سعر واحد بس، أول واحد موجود بالترتيب:
  /// totalPriceInCash ← totalPriceInInstallment ← dailyRent (/ يوم) ←
  /// monthlyRent (/ شهر). `null` لو مفيش ولا واحد.
  ({dynamic value, String? suffixKey})? get headerPrice {
    final data = unitDetailsModel?.data;
    if (data == null) return null;
    bool has(dynamic v) {
      final n = num.tryParse(v?.toString().trim() ?? '');
      return n != null && n != 0;
    }

    if (has(data.totalPriceInCash)) {
      return (value: data.totalPriceInCash, suffixKey: null);
    }
    if (has(data.totalPriceInInstallment)) {
      return (value: data.totalPriceInInstallment, suffixKey: null);
    }
    if (has(data.dailyRent)) {
      return (value: data.dailyRent, suffixKey: LangKeys.perDay);
    }
    if (has(data.monthlyRent)) {
      return (value: data.monthlyRent, suffixKey: LangKeys.perMonth);
    }
    return null;
  }

  Future<void> getUnitDetails({required dynamic unitId}) async {
    emit(GetUnitDetailsLoadingState());
    var result = await unitDetailsRepo!.getUnitDetails(unitId: unitId);
    return result.fold((failure) {
      emit(GetUnitDetailsErrorState(failure.errMessage));
    }, (data) async {
      unitDetailsModel = data;
      emit(GetUnitDetailsSuccessState(data));
    });
  }

  Future<void> sendInquiry({required UnitInquiryParms unitInquiryParms}) async {
    emit(SendUnitInquiryLoadingState());
    var result = await unitDetailsRepo!.sendInquiry(
      unitInquiryParms: unitInquiryParms,
    );
    return result.fold((failure) {
      emit(SendUnitInquiryErrorState(failure.errMessage));
    }, (data) async {
      emit(SendUnitInquirySuccessState());
    });
  }

}