import '../../../../main_imports.dart';

/// لون شارة الحالة حسب الحالة نفسها. مكان واحد لكارت قايمة الطلبات وهيدر
/// تفاصيل الطلب عشان يفضلوا بنفس الألوان.
Color requestStatusColor(dynamic rawStatus) {
  switch (rawStatus?.toString()) {
    case 'new':
      return AppColors.primaryDark;
    case 'in_processing':
      return AppColors.orangeMedium;
    case 'finished':
    case 'completed':
      return AppColors.successDark;
    case 'rejected':
    case 'cancelled':
      return AppColors.errorDark;
    default:
      return AppColors.grayDarkest;
  }
}
