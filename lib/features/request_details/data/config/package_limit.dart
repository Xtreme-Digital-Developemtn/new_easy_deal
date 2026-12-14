/// رسالة "استنفدت عمليات الباقة" — نفس isLimitExhaustedError في
/// package-limit.service.ts على الويب. السيرفر بيرجّع 403 برسالة نصية، فبنتعرف
/// عليها من النص.
class PackageLimit {
  const PackageLimit._();

  static const _patterns = [
    'exceeded maximum allowed operations',
    'exceed maximum allowed number of operations',
    'limit exhausted',
    'operations_limit_exceeded',
    'استنفاد العدد',
    'تجاوز الحد الأقصى',
    'تم استنفاذ العدد',
    'الحد المسموح به من العمليات',
  ];

  static bool isExhausted(String? message) {
    final text = message?.toLowerCase() ?? '';
    return _patterns.any((p) => text.contains(p.toLowerCase()));
  }
}
