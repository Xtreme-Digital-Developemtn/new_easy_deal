import '../models/reply_group.dart';
import '../models/unit.dart';

/// مصدر الوحدة: وحدات مطوّرين ولا وحدات الوسيط نفسه.
enum UnitSource { developers, own }

/// نطاق الكمبوند. `village` موجودة فعلًا في البيانات وكانت ناقصة من
/// الفلاتر في النسخة الأصلية، فوحداتها كانت بتختفي من غير سبب ظاهر.
enum CompoundScope {
  all(null),
  insideCompound('inside_compound'),
  outsideCompound('outside_compound'),
  village('village');

  const CompoundScope(this.value);

  /// القيمة زي ما هي في الـAPI، و`null` معناها «الكل».
  final String? value;
}

/// وحدة مطوّر لو ليها `modelCode` أو اسم مطوّر (في الجذر أو
/// في `additionalDetails` كـfallback).
UnitSource sourceOf(Unit unit) =>
    (unit.modelCode != null ||
        unit.developerName != null ||
        unit.additionalDetails?.developerName != null)
    ? UnitSource.developers
    : UnitSource.own;

/// هل الوحدة داخلة في نطاق الكمبوند المختار؟
bool matchesCompound(Unit unit, CompoundScope scope) {
  final expected = scope.value;
  if (expected == null) return true;
  final compoundType =
      unit.compoundType ??
      unit.additionalDetails?.getField('compoundType')?.toString();
  return compoundType?.trim().toLowerCase() == expected;
}

/// كل الوحدات في كل المجموعات، من غير فلترة.
List<Unit> allUnits(List<ReplyGroup> groups) =>
    groups.expand((group) => group.units).toList(growable: false);

/// بتفلتر وحدات كل مجموعة، وبتشيل المجموعات اللي فضلت فاضية عشان
/// ما يظهرش وسيط من غير أي وحدة تحته.
List<ReplyGroup> applyFilters(
  List<ReplyGroup> groups, {
  required UnitSource source,
  required CompoundScope compound,
}) => groups
    .map(
      (group) => group.copyWith(
        units: group.units
            .where(
              (unit) =>
                  sourceOf(unit) == source && matchesCompound(unit, compound),
            )
            .toList(growable: false),
      ),
    )
    .where((group) => group.units.isNotEmpty)
    .toList(growable: false);

/// المصدر الافتراضي = أول مصدر فيه بيانات فعلًا.
///
/// تثبيته على [UnitSource.own] (زي النسخة الأصلية) بيخلي الشاشة تقول
/// «لا توجد ردود» وهي عندها ردود، لو كل الردود من مطوّرين.
UnitSource defaultSource(List<ReplyGroup> groups) {
  final units = allUnits(groups);
  if (units.isEmpty) return UnitSource.own;
  final hasOwn = units.any((unit) => sourceOf(unit) == UnitSource.own);
  return hasOwn ? UnitSource.own : UnitSource.developers;
}

/// عدد الوحدات في كل مصدر — أزرار الفلترة بتعتمد على **العدد الكلي**
/// مش المفلتر، وإلا المستخدم بيعلق في فلتر فاضي من غير رجعة.
int countForSource(List<ReplyGroup> groups, UnitSource source) =>
    allUnits(groups).where((unit) => sourceOf(unit) == source).length;

/// عدد الوحدات في نطاق كمبوند معيّن داخل مصدر معيّن.
int countForCompound(
  List<ReplyGroup> groups,
  UnitSource source,
  CompoundScope scope,
) => allUnits(groups)
    .where((unit) => sourceOf(unit) == source && matchesCompound(unit, scope))
    .length;
