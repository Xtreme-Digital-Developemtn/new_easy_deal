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
    test('بتعرض الوحدة لو أي sender_id في الـreplyLog هو المستخدم الحالي', () {
      // الـsenderId اللي بيتبعت في الـURL هو المستخدم الحالي (42 هنا)
      final item = _itemWithSenders([7, 42, 9]);

      expect(item.isSentBySender(42), isTrue);
    });

    test('بتخفي الوحدة لو كل الـreplyLog من مرسِلين تانيين', () {
      final item = _itemWithSenders([7, 9]);

      expect(item.isSentBySender(42), isFalse);
    });

    test('بتقرأ sender_id اللي جاي كـString من الـAPI', () {
      final item = _itemWithSenders(['42']);

      expect(item.replyLog!.single.senderId, 42);
      expect(item.isSentBySender(42), isTrue);
    });

    test('من غير replyLog مفيش حاجة تتقارن فبتختفي لو الـsenderId معروف', () {
      final item = SentResponseItem.fromJson({'id': 1});

      expect(item.isSentBySender(42), isFalse);
    });

    test('لو الـsenderId نفسه مش معروف (null/0) بنعرض الكل زي قبل كده', () {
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
}
