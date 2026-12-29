import 'package:flutter_test/flutter_test.dart';
import 'package:algo_tailor/features/tailoring/domain/style_catalogue.dart';
import 'package:algo_tailor/features/tailoring/domain/kandoora_style.dart';

void main() {
  test('default kandoora catalogue matches original option IDs', () {
    expect(kandooraCatalogue.id, 'kandoora');
    expect(kandooraCatalogue.version, 1);
    expect(kandooraCatalogue.groups.map((g) => g.id).toList(), [
      'neck',
      'sleeve',
      'pocket',
      'tassel',
    ]);

    final neck = kandooraCatalogue.groupById('neck')!;
    expect(neck.options.map((o) => o.id).toList(), [
      'round_slit',
      'round_buttons',
      'stand_collar',
    ]);

    final pocket = kandooraCatalogue.groupById('pocket')!;
    expect(pocket.optionById('none')?.label, 'No pocket');
  });

  test('catalogue validates known selections and rejects unknowns', () {
    final style = const KandooraStyle.empty()
        .withSelection(KandooraStyleGroup.neck, KandooraStyleOption.roundSlit)
        .withSelection(KandooraStyleGroup.pocket, KandooraStyleOption.noPocket);
    expect(() => kandooraCatalogue.validate(style.toValues()), returnsNormally);

    expect(
      () => kandooraCatalogue.validate({'sleeve': 'unknown'}),
      throwsFormatException,
    );
    expect(
      () => kandooraCatalogue.validate({'hat': 'round'}),
      throwsFormatException,
    );
  });

  test('a shop can add a style option and select it', () {
    final next = kandooraCatalogue.addOption('neck', 'Mandarin');
    expect(next.version, 2);
    expect(
      next.groupById('neck')!.optionById('custom_mandarin')?.label,
      'Mandarin',
    );
    expect(() => next.validate({'neck': 'custom_mandarin'}), returnsNormally);
    expect(
      () => kandooraCatalogue.validate({'neck': 'custom_mandarin'}),
      throwsFormatException,
    );
    expect(() => next.addOption('neck', 'mandarin'), throwsFormatException);
    final style = const KandooraStyle.empty().withOptionId(
      'neck',
      'custom_mandarin',
    );
    expect(style.selectionFor(KandooraStyleGroup.neck), isNull);
    expect(style.toValues(), {'neck': 'custom_mandarin'});
    expect(KandooraStyle.fromValues(style.toValues()).sameAs(style), isTrue);
  });
}
