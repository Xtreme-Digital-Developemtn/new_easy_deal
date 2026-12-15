/// قواعد الطلب المشتركة بين قايمة الطلبات وشاشة تفاصيل الطلب.
///
/// الـ type والـ status والـ role بيوصلوا من الـAPI بحالات أحرف مختلفة
/// (`Sell` / `sell`)، فكل المقارنات هنا بعد [normalize].
class RequestRules {
  const RequestRules._();

  static String normalize(dynamic value) =>
      value?.toString().trim().toLowerCase() ?? '';

  static bool isSell(dynamic type) => normalize(type) == 'sell';

  static bool isRentOut(dynamic type) => normalize(type) == 'rent_out';

  /// طلبات البيع والتأجير (sell / rent_out) مفيهاش ردود ولا توصيات
  static bool isSellType(dynamic type) => isSell(type) || isRentOut(type);

  static bool isClient(dynamic role) => normalize(role) == 'client';

  static bool isBroker(dynamic role) => normalize(role) == 'broker';
}
