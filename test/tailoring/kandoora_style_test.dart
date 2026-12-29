import 'package:flutter_test/flutter_test.dart';
import 'package:algo_tailor/features/tailoring/data/preview_tailoring_repository.dart';
import 'package:algo_tailor/features/tailoring/domain/kandoora_style.dart';
import 'package:algo_tailor/features/tailoring/presentation/measurement_cubit.dart';

void main() {
  const neck = KandooraStyleGroup.neck;
  const sleeve = KandooraStyleGroup.sleeve;
  const pocket = KandooraStyleGroup.pocket;
  const tassel = KandooraStyleGroup.tassel;

  test('catalogue IDs are unique within their group and round-trip', () {
    for (final group in KandooraStyleGroup.values) {
      final ids = group.options.map((option) => option.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
      expect(ids.length, greaterThanOrEqualTo(3));
      for (final option in group.options) {
        final original = const KandooraStyle.empty().withSelection(
          group,
          option,
        );
        final restored = KandooraStyle.fromValues(original.toValues());
        expect(restored.sameAs(original), isTrue);
      }
    }
  });

  test('unset and explicitly none are different; invalid ids fail closed', () {
    const empty = KandooraStyle.empty();
    final explicitNone = empty.withSelection(
      pocket,
      KandooraStyleOption.noPocket,
    );
    expect(explicitNone.toValues(), {'pocket': 'none'});
    expect(empty.toValues(), isEmpty);
    expect(explicitNone.sameAs(empty), isFalse);
    expect(explicitNone.withSelection(pocket, null).sameAs(empty), isTrue);
    expect(
      () => KandooraStyle.fromValues({'sleeve': 'unknown'}),
      throwsFormatException,
    );
    expect(KandooraStyle.fromValues({'sleeve': 'custom_bell'}).toValues(), {
      'sleeve': 'custom_bell',
    });
    expect(
      () => KandooraStyle.fromValues({'hat': 'round'}),
      throwsFormatException,
    );
    expect(
      () => empty.withSelection(neck, KandooraStyleOption.noPocket),
      throwsArgumentError,
    );
  });

  test(
    'save distinct immutable style snapshots in measurement history',
    () async {
      final repository = PreviewTailoringRepository();
      final cubit = MeasurementCubit(
        repository,
        tenantId: 'A',
        customerId: '1',
      );
      await cubit.load();
      expect(cubit.state.style.selections, isEmpty);
      cubit.editStyle(neck.id, KandooraStyleOption.roundSlit.id);
      cubit.editStyle(sleeve.id, KandooraStyleOption.buttonCuff.id);
      cubit.editStyle(pocket.id, KandooraStyleOption.noPocket.id);
      cubit.editStyle(tassel.id, KandooraStyleOption.removableTassel.id);
      for (final field in cubit.state.template!.activeFields) {
        if (field.required) cubit.edit(field.id, '20');
      }
      await cubit.save();
      expect(cubit.state.history, hasLength(1));
      final first = cubit.state.history.first;
      expect(first.style.toValues(), {
        'neck': 'round_slit',
        'sleeve': 'button_cuff',
        'pocket': 'none',
        'tassel': 'removable',
      });
      expect(
        () => first.style.selections[neck] = KandooraStyleOption.standCollar,
        throwsUnsupportedError,
      );
      cubit.editStyle(neck.id, KandooraStyleOption.standCollar.id);
      cubit.editStyle(pocket.id, null);
      await cubit.save();
      expect(cubit.state.history, hasLength(2));
      expect(
        cubit.state.history.first.style.selectionFor(neck),
        KandooraStyleOption.standCollar,
      );
      expect(cubit.state.history.first.style.selectionFor(pocket), isNull);
      expect(first.style.selectionFor(neck), KandooraStyleOption.roundSlit);
      expect(first.style.selectionFor(pocket), KandooraStyleOption.noPocket);
      await cubit.close();
    },
  );

  test(
    'style-only reuse preserves current measurements and notes; isolates tenants/customers',
    () async {
      final repository = PreviewTailoringRepository();
      final writer = MeasurementCubit(
        repository,
        tenantId: 'A',
        customerId: '1',
      );
      await writer.load();
      for (final field in writer.state.template!.activeFields) {
        if (field.required) writer.edit(field.id, '30');
      }
      writer.editNotes('old notes');
      writer.editStyle(tassel.id, KandooraStyleOption.fixedTassel.id);
      await writer.save();
      final previous = writer.state.history.first;
      final reader = MeasurementCubit(
        repository,
        tenantId: 'A',
        customerId: '1',
      );
      await reader.load();
      reader.edit('chest', '44');
      reader.editNotes('new notes');
      reader.usePreviousStyle(previous);
      expect(
        reader.state.style.selectionFor(tassel),
        KandooraStyleOption.fixedTassel,
      );
      expect(reader.state.draft, {'chest': '44'});
      expect(reader.state.notes, 'new notes');
      reader.usePrevious(previous);
      expect(reader.state.draft['chest'], '30');
      expect(reader.state.notes, 'old notes');
      expect(reader.state.style.sameAs(previous.style), isTrue);
      final foreignTenant = MeasurementCubit(
        repository,
        tenantId: 'B',
        customerId: '1',
      );
      final foreignCustomer = MeasurementCubit(
        repository,
        tenantId: 'A',
        customerId: '2',
      );
      for (final foreign in [foreignTenant, foreignCustomer]) {
        await foreign.load();
        foreign.usePreviousStyle(previous);
        expect(foreign.state.style.selections, isEmpty);
        expect(foreign.state.dirty, isFalse);
        await foreign.close();
      }
      await reader.close();
      await writer.close();
    },
  );

  test('a custom style option is saved with the measurement', () async {
    final repository = PreviewTailoringRepository();
    final cubit = MeasurementCubit(repository, tenantId: 'A', customerId: '1');
    await cubit.load();
    await cubit.addStyleOption('neck', 'Mandarin');
    expect(cubit.state.catalogue.version, 2);
    expect(cubit.state.style.toValues(), {'neck': 'custom_mandarin'});
    for (final field in cubit.state.template!.activeFields) {
      if (field.required) cubit.edit(field.id, '20');
    }
    await cubit.save();
    expect(cubit.state.history.first.style.toValues(), {
      'neck': 'custom_mandarin',
    });
    expect(cubit.state.history.first.catalogueVersion, 2);
    final other = MeasurementCubit(repository, tenantId: 'B', customerId: '1');
    await other.load();
    expect(other.state.catalogue.version, 1);
    await other.close();
    await cubit.close();
  });
}
