import 'package:dartz/dartz.dart';
import 'package:easy_deal/core/errors/failure.dart';
import 'package:easy_deal/features/broker_features/boker_data/data/models/broker_units_model.dart';
import 'package:easy_deal/features/broker_features/boker_data/data/repos/broker_data_repo.dart';
import 'package:easy_deal/features/broker_features/boker_data/presentation/view_model/broker_data_cubit.dart';
import 'package:easy_deal/features/broker_features/boker_data/presentation/view_model/broker_data_states.dart';
import 'package:easy_deal/features/broker_features/broker_developers/data/models/models_response.dart';
import 'package:easy_deal/features/broker_features/broker_developers/data/repos/broker_developers_repo.dart';
import 'package:easy_deal/features/broker_features/broker_developers/presentation/view_model/broker_developers_cubit.dart';
import 'package:easy_deal/features/broker_features/broker_developers/presentation/view_model/broker_developers_states.dart';
import 'package:flutter_test/flutter_test.dart';

/// صفحة من سيرفر وهمي فيه [total] عنصر.
Map<String, dynamic> _page(int total, int limit, int offset, bool sendCount) {
  final end = (offset + limit).clamp(0, total);
  return {
    'data': [
      for (var i = offset; i < end; i++) {'id': i + 1},
    ],
    if (sendCount) 'count': total,
  };
}

class _UnitsRepo extends Fake implements BrokerDataRepo {
  _UnitsRepo(this.total, {this.failAtOffset});

  final int total;
  final int? failAtOffset;
  final filtersSent = <Map<String, dynamic>?>[];

  @override
  Future<Either<Failure, BrokerUnitsModel>> getBrokerUnits({
    required int brokerId,
    required int limit,
    required int offset,
    Map<String, dynamic>? filters,
  }) async {
    filtersSent.add(filters);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    if (offset == failAtOffset) return left(ServerFailure('boom'));
    // الفلتر بيقلل النتيجة، عشان نفرّق بين التحميل القديم والجديد
    final count = filters == null ? total : 120;
    return right(BrokerUnitsModel.fromJson(_page(count, limit, offset, true)));
  }
}

class _ModelsRepo extends Fake implements BrokerDevelopersRepo {
  _ModelsRepo(this.total, {this.sendCount = true, this.failAtOffset});

  final int total;
  final bool sendCount;
  final int? failAtOffset;

  @override
  Future<Either<Failure, ModelsResponse>> getProjectModels(
    int projectId, {
    required int limit,
    required int offset,
  }) async {
    if (offset == failAtOffset) return left(ServerFailure('boom'));
    return right(
      ModelsResponse.fromJson(_page(total, limit, offset, sendCount)),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('وحدات الوسيط', () {
    test('بتتجاب كلها من غير تكرار', () async {
      final c = BrokerDataCubit(_UnitsRepo(250));
      await c.getBrokerUnits(brokerId: 3);
      final units = c.brokerUnitsModel!.data!;
      expect(units.length, 250);
      expect(units.map((u) => u.id).toSet().length, 250);
    });

    test('فلتر جديد أثناء التحميل بيلغي القديم وبيتبعت مع كل صفحة', () async {
      final repo = _UnitsRepo(250);
      final c = BrokerDataCubit(repo);
      final filters = {'unitType': 'villas'};
      final old = c.getBrokerUnits(brokerId: 3);
      await c.getBrokerUnits(brokerId: 3, filters: filters);
      await old;
      expect(c.brokerUnitsModel!.data!.length, 120);
      expect(repo.filtersSent, [null, filters, filters]);
    });

    test('إعادة التحميل بعد إجراء بتحافظ على الفلاتر، ومسحها بيلغيها', () async {
      final repo = _UnitsRepo(50);
      final c = BrokerDataCubit(repo);
      final filters = {'unitType': 'villas'};
      await c.getBrokerUnits(brokerId: 3, filters: filters);
      repo.filtersSent.clear();
      await c.reloadBrokerUnits(brokerId: 3);
      expect(repo.filtersSent, [filters, filters]);

      await c.getBrokerUnits(brokerId: 3);
      repo.filtersSent.clear();
      await c.reloadBrokerUnits(brokerId: 3);
      expect(repo.filtersSent, [null]);
    });

    test('فشل صفحة تانية بيسيب اللي اتحمّل ويبلّغ بالخطأ', () async {
      final c = BrokerDataCubit(_UnitsRepo(250, failAtOffset: 100));
      await c.getBrokerUnits(brokerId: 3);
      expect(c.state, isA<LoadMoreBrokerUnitsErrorState>());
      expect(c.brokerUnitsModel!.data!.length, 100);
    });

    test('قفل الشاشة أثناء التحميل مابيعملش خطأ', () async {
      final c = BrokerDataCubit(_UnitsRepo(250));
      final load = c.getBrokerUnits(brokerId: 3);
      await c.close();
      await load;
    });
  });

  group('نماذج المشروع', () {
    for (final sendCount in [true, false]) {
      test('بتتجاب كلها (count ${sendCount ? 'موجود' : 'مش موجود'})', () async {
        final c = BrokerDevelopersCubit(_ModelsRepo(250, sendCount: sendCount));
        await c.getProjectModels(1);
        expect(c.projectModelsResponse!.data.length, 250);
        expect(c.projectModelsResponse!.count, 250);
      });
    }

    test('فشل صفحة تانية بيسيب اللي اتحمّل ويبلّغ بالخطأ', () async {
      final c = BrokerDevelopersCubit(_ModelsRepo(250, failAtOffset: 100));
      await c.getProjectModels(1);
      expect(c.state, isA<LoadMoreProjectModelsErrorState>());
      expect(c.projectModelsResponse!.data.length, 100);
    });
  });
}
