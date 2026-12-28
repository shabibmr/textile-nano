import 'package:flutter_test/flutter_test.dart';
import 'package:algo_tailor/features/tailoring/domain/style_catalogue.dart';
import 'package:algo_tailor/features/tailoring/domain/kandoora_style.dart';

void main() {
  test('default kandoora catalogue matches original option IDs', () {
    expect(kandooraCatalogue.id, 'kandoora');
    expect(kandooraCatalogue.version, 1);
    expect(kandooraCatalogue.groups.map((g) => g.id).toList(),
      ['neck', 'sleeve', 'pocket', 'tassel']);

    final neck = kandooraCatalogue.groupById('neck')!;
    expect(neck.options.map((o) => o.id).toList(),
      ['round_slit', 'round_buttons', 'stand_collar']);

    final pocket = kandooraCatalogue.groupById('pocket')!;
    expect(pocket.optionById('none')?.label, 'No pocket');
  });

  test('catalogue validates known selections and rejects unknowns', () {
    final style = const KandooraStyle.empty()
        .withSelection(KandooraStyleGroup.neck, KandooraStyleOption.roundSlit)
        .withSelection(KandooraStyleGroup.pocket, KandooraStyleOption.noPocket);
    expect(() => kandooraCatalogue.validate(style.toValues()), returnsNormally);

    expect(() => kandooraCatalogue.validate({'sleeve': 'unknown'}),
      throwsFormatException);
    expect(() => kandooraCatalogue.validate({'hat': 'round'}),
      throwsFormatException);
  });
}
