import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:easy_deal/core/app_services/local_services/cache_helper.dart';
import 'package:easy_deal/core/errors/failure.dart';
import 'package:easy_deal/features/create_request/data/repos/create_request_repo.dart';
import 'package:easy_deal/features/create_request/presentation/view_model/create_request_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// بيمسك البيانات المبعوتة ويرجّع فشل عشان الشاشة متتنقلش.
class _CapturingRepo implements CreateRequestRepo {
  FormData? sent;

  @override
  Future<Either<Failure, Map<String, dynamic>>> createRequest(FormData formData) async {
    sent = formData;
    return Left(ServerFailure('stop'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<Map<String, String>> _submit(
  WidgetTester tester, {
  required String scope,
  required String type,
  required String unit,
  required Map<String, String> values,
}) async {
  SharedPreferences.setMockInitialValues({'userId': 1});
  await CacheHelper.init();
  late BuildContext context;
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(body: Builder(builder: (c) {
      context = c;
      return const SizedBox();
    })),
  ));

  final repo = _CapturingRepo();
  final cubit = CreateRequestCubit(repo)
    ..selectedSpecializationValue = scope
    ..selectedDealTypeValue = type
    ..selectedUnitTypeValue = unit
    ..formValues.addAll(values);
  await cubit.submitCreateRequest(context);
  return Map.fromEntries(repo.sent!.fields);
}

void main() {
  testWidgets('الحقول اللي كانت ناقصة بتتبعت مع الطلب', (tester) async {
    const values = {
      'groundArea': '500',
      'buildingArea': '300',
      'landArea': '400',
      'terraceArea': '40',
      'unitLayoutStatus': 'some_layout',
      'rentDateMin': '2027-01-01',
      'rentDateMax': '2027-06-01',
    };
    final fields = await _submit(
      tester,
      scope: 'purchase_sell_outside_compound',
      type: 'sell',
      unit: 'residential_lands',
      values: values,
    );
    for (final entry in values.entries) {
      expect(fields['attributes[${entry.key}]'], entry.value, reason: entry.key);
    }
  });

  testWidgets('الحقول الفاضية مش بتتبعت', (tester) async {
    final fields = await _submit(
      tester,
      scope: 'purchase_sell_outside_compound',
      type: 'sell',
      unit: 'apartments',
      values: const {},
    );
    for (final name in ['groundArea', 'landArea', 'terraceArea', 'unitLayoutStatus', 'rentDateMin']) {
      expect(fields.containsKey('attributes[$name]'), isFalse, reason: name);
    }
  });
}
