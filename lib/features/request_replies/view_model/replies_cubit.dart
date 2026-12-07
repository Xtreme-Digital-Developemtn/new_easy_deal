import 'package:easy_deal/lang/lang_keys.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/request_replies_repo.dart';
import '../logic/filters.dart';
import '../models/current_user.dart';
import '../models/unit.dart';
import 'replies_state.dart';

/// منطق شاشتي الردود: تحميل، فلترة، تحديد، ترتيب، باجينيشن، وإجراءات.
///
/// كل الحجب والفلترة في `logic/` — الـcubit ده بيدير الحالة بس.
class RepliesCubit extends Cubit<RepliesState> {
  RepliesCubit({
    required this.repo,
    required this.requestId,
    required this.currentUser,
    int pageSize = 10,
  }) : super(RepliesState(pageSize: pageSize));

  final RequestRepliesRepo repo;
  final int requestId;
  final CurrentUser currentUser;

  /// زرار «الرد» بيظهر بس لما بيانات الطلب توصل وتتأكد إن المستخدم
  /// **مش** صاحب الطلب — محدش بيرد على طلبه.
  ///
  /// التقييم قبل وصول البيانات كان بيظهّر الزرار لحظيًا لصاحب الطلب.
  bool get canReply {
    final request = state.request;
    if (request == null) return false;
    if (request.ownerId == null) return false;
    return request.ownerId != currentUser.id;
  }

  /// بيظهر لعميل الطلب لحد ما الاتفاق يتم.
  bool get canCompleteDeal =>
      state.request != null &&
      currentUser.normalizedRole == 'client' &&
      !state.dealDone;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearFailure: true));
    try {
      final payload = await repo.fetchReplies(requestId: requestId);
      emit(
        state.copyWith(
          isLoading: false,
          clearFailure: true,
          groups: payload.groups,
          request: payload.request,
          // الفلتر الافتراضي = أول مصدر فيه بيانات فعلًا، مش `own` دايمًا.
          source: defaultSource(payload.groups),
          compound: CompoundScope.all,
          selectedUnitIds: const {},
          page: 0,
          // تحميل جديد = جلسة جديدة: زرار الرد بيرجع شغال.
          replySent: false,
        ),
      );
    } catch (error) {
      // ⚠️ البيانات القديمة بتفضل زي ما هي: الخطأ حالة مستقلة عن الفراغ.
      emit(state.copyWith(isLoading: false, failure: _failureOf(error)));
    }
  }

  void changeSource(UnitSource source) {
    if (source == state.source) return;
    emit(
      state.copyWith(
        source: source,
        // أي تغيير في الفلتر بيفرّغ التحديد، وإلا المستخدم بيبعت وحدات
        // مش شايفها.
        selectedUnitIds: const {},
        page: 0,
      ),
    );
  }

  void changeCompound(CompoundScope compound) {
    if (compound == state.compound) return;
    emit(
      state.copyWith(compound: compound, selectedUnitIds: const {}, page: 0),
    );
  }

  void sortBy(String field) {
    final sameField = state.sortField == field;
    emit(
      state.copyWith(
        sortField: field,
        // أول ضغطة تصاعدي، وبعدها بيتبادل.
        sortAscending: sameField ? !state.sortAscending : true,
        page: 0,
      ),
    );
  }

  void changePage(int page) {
    final clamped = page.clamp(0, state.pageCount - 1);
    if (clamped == state.page) return;
    emit(state.copyWith(page: clamped));
  }

  void toggleUnit(int unitId) {
    final selected = Set<int>.from(state.selectedUnitIds);
    if (!selected.remove(unitId)) selected.add(unitId);
    emit(state.copyWith(selectedUnitIds: selected));
  }

  /// «تحديد الكل» بيشتغل على **المرئي** بس.
  void toggleSelectAll() {
    final visibleIds = state.visibleUnits.map((unit) => unit.id).toSet();
    final allSelected =
        visibleIds.isNotEmpty &&
        visibleIds.every(state.selectedUnitIds.contains);
    emit(state.copyWith(selectedUnitIds: allSelected ? const {} : visibleIds));
  }

  bool isSelected(Unit unit) => state.selectedUnitIds.contains(unit.id);

  bool get areAllVisibleSelected {
    final visibleIds = state.visibleUnits.map((unit) => unit.id).toSet();
    return visibleIds.isNotEmpty &&
        visibleIds.every(state.selectedUnitIds.contains);
  }

  /// بيبعت الوحدات المحددة كرد على الطلب.
  ///
  /// بيرجّع `true` عند النجاح، وساعتها [RepliesState.replySent] بتبقى
  /// `true` فالزرار يتعطّل **فعليًا** (`onPressed: null`) مش شكليًا بس.
  Future<bool> sendReply() async {
    if (state.replySent ||
        state.selectedUnitIds.isEmpty ||
        state.isSubmitting) {
      return false;
    }
    emit(state.copyWith(isSubmitting: true, clearFailure: true));
    try {
      await repo.sendReply(
        requestId: requestId,
        unitIds: state.selectedUnitIds.toList(growable: false),
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          replySent: true,
          selectedUnitIds: const {},
        ),
      );
      return true;
    } catch (error) {
      emit(state.copyWith(isSubmitting: false, failure: _failureOf(error)));
      return false;
    }
  }

  /// بيتم الطلب وبيخزّن حالة الطلب الجديدة الجاية من السيرفر.
  Future<bool> completeDeal() async {
    if (!canCompleteDeal || state.isSubmitting) return false;
    emit(state.copyWith(isSubmitting: true, clearFailure: true));
    try {
      final request = await repo.completeDeal(requestId: requestId);
      emit(state.copyWith(isSubmitting: false, request: request));
      return true;
    } catch (error) {
      emit(state.copyWith(isSubmitting: false, failure: _failureOf(error)));
      return false;
    }
  }

  Future<bool> archiveReply(Unit unit) async {
    final unitId = unit.id;
    if (state.isSubmitting) return false;
    emit(state.copyWith(isSubmitting: true, clearFailure: true));
    try {
      await repo.archiveReply(requestId: requestId, unitId: unitId);
      final groups = state.groups
          .map(
            (group) => group.copyWith(
              units: group.units
                  .where((item) => item.id != unitId)
                  .toList(growable: false),
            ),
          )
          .toList(growable: false);
      final selected = Set<int>.from(state.selectedUnitIds)..remove(unitId);
      emit(
        state.copyWith(
          isSubmitting: false,
          groups: groups,
          selectedUnitIds: selected,
        ),
      );
      return true;
    } catch (error) {
      emit(state.copyWith(isSubmitting: false, failure: _failureOf(error)));
      return false;
    }
  }

  static RepliesFailure _failureOf(Object error) {
    if (error is PackageLimitException) {
      return RepliesFailure(
        messageKey: LangKeys.packageLimitExceeded,
        args: {'date': error.renewalDate ?? '-'},
        serverMessage: error.message,
      );
    }
    return const RepliesFailure(messageKey: LangKeys.repliesLoadFailed);
  }
}
