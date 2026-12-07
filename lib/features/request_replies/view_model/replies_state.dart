import '../data/request_replies_repo.dart';
import '../logic/filters.dart';
import '../models/reply_group.dart';
import '../models/unit.dart';

/// خطأ جاهز للعرض: مفتاح ترجمة + بدائله، أو رسالة جاهزة من السيرفر.
class RepliesFailure {
  const RepliesFailure({
    required this.messageKey,
    this.args = const {},
    this.serverMessage,
  });

  final String messageKey;
  final Map<String, String> args;
  final String? serverMessage;
}

/// حالة شاشتي الردود.
///
/// التحميل والخطأ والفراغ **حالات منفصلة**: تفضية الليستة عند الخطأ
/// (زي النسخة الأصلية) بتخلي الشاشة تقول «لا توجد ردود» وهي في الحقيقة
/// فشلت في التحميل.
class RepliesState {
  const RepliesState({
    this.isLoading = false,
    this.failure,
    this.groups = const [],
    this.request,
    this.source = UnitSource.own,
    this.compound = CompoundScope.all,
    this.selectedUnitIds = const {},
    this.sortField,
    this.sortAscending = true,
    this.page = 0,
    this.pageSize = 10,
    this.isSubmitting = false,
    this.replySent = false,
  });

  final bool isLoading;
  final RepliesFailure? failure;

  /// البيانات الخام قبل الفلترة — بتفضل موجودة حتى لما الفلتر الحالي
  /// فاضي، عشان أزرار الفلترة تعتمد على العدد الكلي.
  final List<ReplyGroup> groups;

  /// `null` لحد ما بيانات الطرب توصل — الزراير المبنية عليها بتفضل
  /// مخفية لحد ساعتها.
  final RequestInfo? request;

  final UnitSource source;
  final CompoundScope compound;
  final Set<int> selectedUnitIds;
  final String? sortField;
  final bool sortAscending;
  final int page;
  final int pageSize;
  final bool isSubmitting;
  final bool replySent;

  /// المجموعات بعد الفلترة، من غير المجموعات اللي فضلت فاضية.
  List<ReplyGroup> get visibleGroups =>
      applyFilters(groups, source: source, compound: compound);

  /// الوحدات المرئية فعلًا — فحص وجود البيانات في الأعمدة لازم يبقى
  /// عليها هي، لا على [groups].
  List<Unit> get visibleUnits => allUnits(visibleGroups);

  int get totalUnits => allUnits(groups).length;

  bool get isEmptyOverall => !isLoading && failure == null && totalUnits == 0;

  bool get isEmptyForFilter =>
      !isLoading && failure == null && totalUnits > 0 && visibleUnits.isEmpty;

  bool get dealDone => request?.dealDone ?? false;

  int get pageCount {
    final total = visibleUnits.length;
    if (total == 0) return 1;
    return (total + pageSize - 1) ~/ pageSize;
  }

  RepliesState copyWith({
    bool? isLoading,
    RepliesFailure? failure,
    bool clearFailure = false,
    List<ReplyGroup>? groups,
    RequestInfo? request,
    UnitSource? source,
    CompoundScope? compound,
    Set<int>? selectedUnitIds,
    String? sortField,
    bool? sortAscending,
    int? page,
    int? pageSize,
    bool? isSubmitting,
    bool? replySent,
  }) => RepliesState(
    isLoading: isLoading ?? this.isLoading,
    failure: clearFailure ? null : (failure ?? this.failure),
    groups: groups ?? this.groups,
    request: request ?? this.request,
    source: source ?? this.source,
    compound: compound ?? this.compound,
    selectedUnitIds: selectedUnitIds ?? this.selectedUnitIds,
    sortField: sortField ?? this.sortField,
    sortAscending: sortAscending ?? this.sortAscending,
    page: page ?? this.page,
    pageSize: pageSize ?? this.pageSize,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    replySent: replySent ?? this.replySent,
  );
}
