import 'dart:convert';
import 'dart:typed_data';

import 'package:algo_tailor/features/tailoring/data/api_tailoring_repository.dart';
import 'package:algo_tailor/features/tailoring/domain/kandoora_style.dart';
import 'package:algo_tailor/features/tailoring/domain/measurements.dart';
import 'package:algo_tailor/features/tailoring/domain/stitching_service.dart';
import 'package:algo_tailor/features/tailoring/presentation/measurement_cubit.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Keeps posted records, like the server does, and returns them newest first.
class _Server implements HttpClientAdapter {
  final records = <Map<String, dynamic>>[];
  final paths = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    paths.add('${options.method} ${options.path}');
    Object body = records.reversed.toList();
    if (options.method == 'POST') {
      final record = {
        ...jsonDecode(jsonEncode(options.data)) as Map<String, dynamic>,
        'created_at': '2026-12-28T10:00:00.000Z',
      };
      records.add(record);
      body = record;
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      options.method == 'POST' ? 201 : 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('a saved measurement is read back by a new repository', () async {
    final server = _Server();
    final dio = Dio(BaseOptions(baseUrl: 'http://shop.test/api'))
      ..httpClientAdapter = server;

    await ApiTailoringRepository(dio).save(
      MeasurementRevision(
        id: 'revision-1',
        tenantId: 'A',
        customerId: '7',
        templateId: 'kandoora',
        templateVersion: 1,
        basis: MeasurementBasis.finishedGarment,
        createdAt: DateTime.utc(2026, 12, 28),
        values: {'chest': 1016000, 'backLength': 1422400},
        notes: 'loose fit',
        style: KandooraStyle.fromValues({'neck': 'stand_collar'}),
        stitching: StitchingSelection(services: [defaultStitchingServices.first]),
      ),
    );
    final history = await ApiTailoringRepository(dio).history('A', '7', 'kandoora');

    expect(server.paths, [
      'POST /contacts/7/measurements',
      'GET /contacts/7/measurements',
    ]);
    expect(
      (server.records.single['values'] as List).map((row) => row['label']),
      ['Chest', 'Back length'],
    );
    final saved = history.single;
    expect(saved.id, 'revision-1');
    expect(saved.tenantId, 'A');
    expect(saved.customerId, '7');
    expect(saved.values, {'chest': 1016000, 'backLength': 1422400});
    expect(saved.notes, 'loose fit');
    expect(saved.style.toValues(), {'neck': 'stand_collar'});
    expect(saved.stitching.services.single.basePrice, 5000);
    expect(saved.createdAt, DateTime.utc(2026, 12, 28, 10));
  });

  test('an unknown style is left out with a notice instead of failing', () async {
    final server = _Server()
      ..records.add({
        'id': 'revision-2',
        'template_id': 'kandoora',
        'template_version': 1,
        'values': [
          {'field_id': 'chest', 'label': 'Chest', 'micrometres': 1016000},
        ],
        'style': {'neck': 'stand_collar', 'sleeve': 'bell', 'hat': 'round'},
        'stitching': <Object>[],
        'notes': '',
        'created_at': '2026-12-28T10:00:00.000Z',
      });
    final dio = Dio(BaseOptions(baseUrl: 'http://shop.test/api'))
      ..httpClientAdapter = server;
    final cubit = MeasurementCubit(
      ApiTailoringRepository(dio),
      tenantId: 'A',
      customerId: '7',
    );

    await cubit.load();

    expect(cubit.state.history.single.style.toValues(), {'neck': 'stand_collar'});
    expect(cubit.state.message, contains('not recognised'));
    await cubit.close();
  });
}
