import 'package:flutter/foundation.dart';

/// `debugPrint` بتطبع في الـ release كمان، والرسايل هنا ممكن يبقى فيها بيانات
/// حساسة (زي الباسورد في arguments التنقل أو الـ FCM token)، فالطباعة في
/// الـ debug بس.
void _log(String color, String msg) {
  if (kDebugMode) debugPrint('\x1B[${color}m$msg\x1B[0m');
}

void logError(String msg) => _log('31', msg);

void logSuccess(String msg) => _log('32', msg);

void logWarning(String msg) => _log('33', msg);
