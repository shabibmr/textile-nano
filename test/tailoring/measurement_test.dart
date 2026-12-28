import 'package:flutter_test/flutter_test.dart';
import 'package:algo_tailor/features/tailoring/domain/measurements.dart';
import 'package:algo_tailor/features/tailoring/data/preview_tailoring_repository.dart';
import 'package:algo_tailor/features/tailoring/presentation/measurement_cubit.dart';

void main() {
  group('measurement units', () {
    test('decimals and common fractions normalize identically', () {
      expect(parseMeasurement('16 1/2', MeasurementUnit.inch), 419100);
      expect(parseMeasurement('16½', MeasurementUnit.inch), 419100);
      expect(parseMeasurement('16.5', MeasurementUnit.inch), 419100);
      expect(parseMeasurement('1/8', MeasurementUnit.inch), 3175);
      expect(parseMeasurement('41.91', MeasurementUnit.centimetre), 419100);
    });

    test('reject invalid measurements without silently defaulting to zero', () {
      for (final invalid in ['', '0', '-2', 'NaN', 'Infinity', '1/0', '2e3', 'x', '999999']) {
        expect(parseMeasurement(invalid, MeasurementUnit.inch), isNull, reason: invalid);
      }
    });

    test('canonical lengths survive unit conversion formatting', () {
      for (final canonical in [1, 3175, 25400, 419100, 1000000]) {
        for (final unit in MeasurementUnit.values) {
          expect(parseMeasurement(formatMeasurement(canonical, unit), unit), canonical);
        }
      }
    });
  });

  test('scope history by tenant, customer and garment; preserve prior versions', () async {
    final repository = PreviewTailoringRepository();
    final a = MeasurementCubit(repository, tenantId: 'tenant-a', customerId: 'customer-a');
    await a.load();
    for (final field in a.state.template!.activeFields) {
      if (field.required) a.edit(field.id, '10');
    }
    await a.save();
    expect(a.state.history, hasLength(1));
    final first = a.state.history.first;
    a.edit('chest', '11');
    await a.save();
    expect(a.state.history, hasLength(2));
    expect(first.values['chest'], 254000);
    expect(a.state.history.first.values['chest'], 279400);
    expect(() => first.values['chest'] = 2, throwsUnsupportedError);
    expect(await repository.history('tenant-b', 'customer-a', 'kandoora'), isEmpty);
    expect(await repository.history('tenant-a', 'customer-b', 'kandoora'), isEmpty);
    expect(await repository.history('tenant-a', 'customer-a', 'shirt'), isEmpty);
    final other = MeasurementCubit(repository, tenantId: 'tenant-b', customerId: 'customer-a');
    await other.load();
    other.usePrevious(first);
    expect(other.state.draft, isEmpty);
    await other.close();
    await a.close();
  });

  test('required and invalid entries block save; unit toggle preserves entered values', () async {
    final repository = PreviewTailoringRepository();
    final cubit = MeasurementCubit(repository, tenantId: 'tenant', customerId: 'customer');
    await cubit.load();
    cubit.edit('length', '56½');
    cubit.edit('chest', 'bad');
    cubit.changeUnit(MeasurementUnit.centimetre);
    expect(cubit.state.unit, MeasurementUnit.inch);
    await cubit.save();
    expect(cubit.state.errors['neck'], 'Required');
    expect(cubit.state.errors['chest'], 'Invalid value');
    expect(cubit.state.history, isEmpty);
    cubit.edit('chest', '44');
    cubit.changeUnit(MeasurementUnit.centimetre);
    expect(cubit.state.draft['length'], '143.51');
    expect(cubit.state.draft['chest'], '111.76');
    cubit.changeUnit(MeasurementUnit.inch);
    expect(cubit.state.draft['length'], '56.5');
    await cubit.close();
  });

  test('template revisions are tenant scoped and disabled fields cannot be saved', () async {
    final repository = PreviewTailoringRepository();
    final cubit = MeasurementCubit(repository, tenantId: 'a', customerId: 'customer');
    await cubit.load();
    final initial = cubit.state.template!;
    expect(initial.version, 1);
    await cubit.updateTemplate(initial.fields.map((f) =>
        f.id == 'hip' ? f.copyWith(enabled: false) : f).toList());
    expect(cubit.state.template!.version, 2);
    expect(cubit.state.template!.activeFields.any((f) => f.id == 'hip'), isFalse);
    expect((await repository.template('b')).version, 1);
    cubit.edit('hip', '40');
    expect(cubit.state.draft.containsKey('hip'), isFalse);
    await cubit.close();
  });
}
