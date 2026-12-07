import 'package:easy_deal/features/broker_features/boker_data/data/models/broker_units_model.dart'
    as broker_units;
import 'package:easy_deal/features/request_details/data/models/replies_model.dart';
import 'package:easy_deal/features/request_details/data/models/sent_responses_model.dart';
import 'package:flutter_test/flutter_test.dart';

SentResponseItem _itemWithSenders(List<Object?> senderIds) {
  return SentResponseItem.fromJson({
    'id': 1,
    'replyLog': [
      for (final senderId in senderIds) {'sender_id': senderId},
    ],
  });
}

void main() {
  group('SentResponseItem.isSentBySender', () {
    test(
      'كل البيانات (showAllData) لو أي sender_id في الـreplyLog هو المستخدم الحالي',
      () {
        // الـsenderId اللي بيتبعت في الـURL هو المستخدم الحالي (42 هنا)
        final item = _itemWithSenders([7, 42, 9]);

        expect(item.isSentBySender(42), isTrue);
      },
    );

    test('البيانات الحساسة بتختفي لو كل الـreplyLog من مرسِلين تانيين', () {
      final item = _itemWithSenders([7, 9]);

      expect(item.isSentBySender(42), isFalse);
    });

    test('بتقرأ sender_id اللي جاي كـString من الـAPI', () {
      final item = _itemWithSenders(['42']);

      expect(item.replyLog!.single.senderId, 42);
      expect(item.isSentBySender(42), isTrue);
    });

    test(
      'من غير replyLog مفيش حاجة تتقارن فالحساسة بتختفي لو الـsenderId معروف',
      () {
        final item = SentResponseItem.fromJson({'id': 1});

        expect(item.isSentBySender(42), isFalse);
      },
    );

    test('لو الـsenderId نفسه مش معروف (null/0) بنعرض كل البيانات', () {
      final item = _itemWithSenders([7]);

      expect(item.isSentBySender(null), isTrue);
      expect(item.isSentBySender(0), isTrue);
    });
  });

  test('ReplyLog.isSentBySender بيقارن الـsender_id بالمستخدم الحالي', () {
    final log = ReplyLog.fromJson({'sender_id': '42'});

    expect(log.isSentBySender(42), isTrue);
    expect(log.isSentBySender(7), isFalse);
    expect(log.isSentBySender(null), isFalse);
    expect(log.isSentBySender(0), isFalse);
  });

  test('بيحتفظ بالـraw الأصلي لعرض كل البيانات', () {
    final item = SentResponseItem.fromJson({
      'id': 1,
      'someExtraFieldFromApi': 'x',
    });

    expect(item.raw?['someExtraFieldFromApi'], 'x');
  });

  group('الردود المستلمة — نفس شرط المُرسِل (Units.isSentBySender)', () {
    Units unitWithSenders(List<Object?> senderIds) {
      return Units.fromJson({
        'id': 1,
        'replyLog': [
          for (final senderId in senderIds) {'sender_id': senderId},
        ],
      });
    }

    test('كل البيانات لو أي sender_id هو المستخدم الحالي', () {
      expect(unitWithSenders([7, 42, 9]).isSentBySender(42), isTrue);
    });

    test('الحساسة بتختفي لو كل الـreplyLog من مُرسِلين تانيين', () {
      expect(unitWithSenders([7, 9]).isSentBySender(42), isFalse);
    });

    test('من غير replyLog الحساسة بتختفي لو الـsenderId معروف', () {
      expect(Units.fromJson({'id': 1}).isSentBySender(42), isFalse);
    });

    test('لو الـsenderId مش معروف (null/0) بنعرض الكل — زي المرسلة', () {
      final unit = unitWithSenders([7]);
      expect(unit.isSentBySender(null), isTrue);
      expect(unit.isSentBySender(0), isTrue);
    });

    test('بتقرأ sender_id اللي جاي كـString من الـAPI', () {
      expect(unitWithSenders(['42']).isSentBySender(42), isTrue);
    });

    test('ReplyLog بتاع المستلمة بيقارن الـsender_id بالمستخدم الحالي', () {
      final log = broker_units.ReplyLog.fromJson({'sender_id': '42'});

      expect(log.isSentBySender(42), isTrue);
      expect(log.isSentBySender(7), isFalse);
      expect(log.isSentBySender(null), isFalse);
      expect(log.isSentBySender(0), isFalse);
    });
  });
}
