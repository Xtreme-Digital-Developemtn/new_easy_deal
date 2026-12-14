import 'package:easy_deal/features/requests/data/config/request_translations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RequestTranslations follows the locale', () {
    test('API-cased keys resolve in both languages', () {
      expect(RequestTranslations.type('Sell', true), 'بيع');
      expect(RequestTranslations.type('Sell', false), 'Sell');
      expect(RequestTranslations.unit('Apartments', true), 'شقة');
      expect(RequestTranslations.unit('Apartments', false), 'Apartments');
      expect(RequestTranslations.status('in_processing', true), 'جاري تنفيذ طلبك');
      expect(RequestTranslations.status('in_processing', false), 'Your request is in progress');
    });

    test('filter-cased keys resolve through normalization', () {
      expect(RequestTranslations.type('sell', true), 'بيع');
      expect(RequestTranslations.type('rent_out', false), 'Rent Out');
      expect(
        RequestTranslations.specializationScope(
            'purchase_sell_outside_compound', false),
        'Purchase / Sell Outside Compound',
      );
      expect(
        RequestTranslations.specializationScope(
            'Purchase Sell Outside Compound', true),
        'شراء/بيع خارج الكمبوند',
      );
      expect(
        RequestTranslations.specializationScope(
            'rentals_inside_compound', true),
        'ايجارات داخل كمبوند',
      );
    });

    test('title combines type and unit per locale', () {
      expect(RequestTranslations.title('Sell', 'Apartments', true), 'بيع شقة');
      expect(
          RequestTranslations.title('Sell', 'Apartments', false), 'Sell Apartments');
    });

    test('unknown values pass through unchanged', () {
      expect(RequestTranslations.status('teleported', false), 'teleported');
      expect(RequestTranslations.type(null, true), '');
    });
  });
}
