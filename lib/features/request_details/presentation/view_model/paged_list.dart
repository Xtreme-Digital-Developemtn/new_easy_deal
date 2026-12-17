import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';

/// قايمة بتتجاب **كلها** صفحة ورا صفحة لحد ما توصل لإجمالي السيرفر، وكل صفحة
/// بتظهر أول ما توصل. مستخدمة للردود والردود المعلقة والتوصيات ووحدات الوسيط
/// ونماذج المشروع.
class PagedList<T> {
  PagedList({required this.idOf, this.pageSize = 10});

  /// عدد العناصر المطلوبة في كل ريكوست
  final int pageSize;

  /// id العنصر، عشان نفس العنصر مايتكررش لو السيرفر رجّعه في صفحتين
  final int? Function(T item) idOf;

  List<T> items = [];
  int totalCount = 0;
  bool hasMore = true;
  bool isLoadingMore = false;

  /// رقم آخر تحميل. فتح الصفحة وفتح التاب بينادوا التحميل ورا بعض، فالتحميل
  /// الأحدث بيلغي القديم بدل ما الاتنين يكتبوا في نفس الليستة.
  int _loadId = 0;

  void clear() {
    items = [];
    totalCount = 0;
  }

  /// [onPage] و[onError] بيتندهوا بعد ما بيانات القايمة تتحدّث، و`isFirstPage`
  /// بتفرّق بين أول صفحة واللي بعدها (اللي اتجاب قبل كده بيفضل ظاهر).
  Future<void> loadAll<M>({
    required Future<Either<Failure, M>> Function(int limit, int offset) fetch,
    required List<T>? Function(M page) itemsOf,
    required int? Function(M page) totalOf,
    required bool Function() isCancelled,
    required void Function() onStart,
    required void Function(M page, bool isFirstPage) onPage,
    required void Function(String error, bool isFirstPage) onError,
  }) async {
    final loadId = ++_loadId;
    clear();
    hasMore = true;
    isLoadingMore = false;
    onStart();

    final loaded = <T>[];
    final seenIds = <int>{};
    var offset = 0;
    var isFirstPage = true;
    var keepGoing = true;

    while (keepGoing) {
      final result = await fetch(pageSize, offset);
      // تحميل أحدث بدأ (أو الصفحة اتقفلت): سيب النتيجة دي
      if (loadId != _loadId || isCancelled()) return;

      keepGoing = result.fold(
        (failure) {
          isLoadingMore = false;
          hasMore = false;
          onError(failure.errMessage, isFirstPage);
          return false;
        },
        (page) {
          final newItems = itemsOf(page) ?? <T>[];
          offset += newItems.length;
          for (final item in newItems) {
            final id = idOf(item);
            if (id == null || seenIds.add(id)) loaded.add(item);
          }
          final total = totalOf(page) ?? 0;
          items = List.of(loaded);
          totalCount = total > 0 ? total : loaded.length;
          hasMore =
              newItems.isNotEmpty &&
              (total > 0 ? offset < total : newItems.length >= pageSize);
          isLoadingMore = hasMore;
          onPage(page, isFirstPage);
          return hasMore;
        },
      );
      isFirstPage = false;
    }
  }
}
