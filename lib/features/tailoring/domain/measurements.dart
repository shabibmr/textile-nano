import 'kandoora_style.dart';
import 'stitching_service.dart';
import 'style_catalogue.dart';

/// The units displayed to the operator. Canonical storage is integer micrometres.
enum MeasurementUnit {
  inch(25400, 'in'),
  centimetre(10000, 'cm');

  const MeasurementUnit(this.micrometres, this.symbol);
  final int micrometres;
  final String symbol;
}

/// Accept decimals and mixed/simple fractions (e.g. 16 1/2, 16½).
/// Invalid, non-positive and implausibly large lengths return null.
int? parseMeasurement(String text, MeasurementUnit unit) {
  final normalized = text
      .trim()
      .replaceAll('½', ' 1/2')
      .replaceAll('¼', ' 1/4')
      .replaceAll('¾', ' 3/4')
      .replaceAll('⅛', ' 1/8')
      .replaceAll('⅜', ' 3/8')
      .replaceAll('⅝', ' 5/8')
      .replaceAll('⅞', ' 7/8')
      .trim();
  double? value;
  if (RegExp(r'^\d+(?:\.\d+)?$|^\.\d+$').hasMatch(normalized)) {
    value = double.tryParse(normalized);
  } else {
    final match = RegExp(
      r'^(?:(\d+)\s+)?(\d+)\s*/\s*(\d+)$',
    ).firstMatch(normalized);
    if (match != null) {
      final whole = double.tryParse(match[1] ?? '0');
      final numerator = double.tryParse(match[2]!);
      final denominator = double.tryParse(match[3]!);
      if (whole != null &&
          numerator != null &&
          denominator != null &&
          denominator > 0) {
        value = whole + numerator / denominator;
      }
    }
  }
  if (value == null || !value.isFinite || value <= 0) return null;
  final canonical = value * unit.micrometres;
  if (canonical < 0.5 || canonical > 10000000) return null;
  return canonical.round();
}

String formatMeasurement(int micrometres, MeasurementUnit unit) =>
    (micrometres / unit.micrometres)
        .toStringAsFixed(6)
        .replaceFirst(RegExp(r'\.?0+$'), '');

enum MeasurementBasis { finishedGarment, body }

enum MeasurementKind { length, circumference }

class MeasurementField {
  const MeasurementField({
    required this.id,
    required this.label,
    required this.kind,
    this.enabled = true,
    this.required = true,
  });

  final String id;
  final String label;
  final MeasurementKind kind;
  final bool enabled;
  final bool required;

  MeasurementField copyWith({bool? enabled, bool? required}) =>
      MeasurementField(
        id: id,
        label: label,
        kind: kind,
        enabled: enabled ?? this.enabled,
        required: required ?? this.required,
      );
}

class GarmentTemplate {
  GarmentTemplate({
    required this.id,
    required this.version,
    required this.name,
    required List<MeasurementField> fields,
  }) : fields = List.unmodifiable(fields);

  final String id;
  final int version;
  final String name;
  final List<MeasurementField> fields;

  Iterable<MeasurementField> get activeFields =>
      fields.where((field) => field.enabled);

  static GarmentTemplate kandoora() => GarmentTemplate(
    id: 'kandoora',
    version: 1,
    name: 'Kandoora',
    fields: const [
      MeasurementField(
        id: 'length',
        label: 'Length',
        kind: MeasurementKind.length,
      ),
      MeasurementField(
        id: 'neck',
        label: 'Neck',
        kind: MeasurementKind.circumference,
      ),
      MeasurementField(
        id: 'chest',
        label: 'Chest',
        kind: MeasurementKind.circumference,
      ),
      MeasurementField(
        id: 'waist',
        label: 'Waist',
        kind: MeasurementKind.circumference,
      ),
      MeasurementField(
        id: 'hip',
        label: 'Hip',
        kind: MeasurementKind.circumference,
      ),
      MeasurementField(
        id: 'sleeve',
        label: 'Sleeve',
        kind: MeasurementKind.length,
      ),
      MeasurementField(
        id: 'cuff',
        label: 'Cuff',
        kind: MeasurementKind.circumference,
      ),
      MeasurementField(
        id: 'hem',
        label: 'Hem',
        kind: MeasurementKind.circumference,
      ),
      MeasurementField(
        id: 'shoulder',
        label: 'Shoulder',
        kind: MeasurementKind.length,
      ),
      MeasurementField(
        id: 'armhole',
        label: 'Armhole',
        kind: MeasurementKind.circumference,
      ),
      MeasurementField(
        id: 'backLength',
        label: 'Back length',
        kind: MeasurementKind.length,
        required: false,
      ),
    ],
  );

  GarmentTemplate revise(List<MeasurementField> newFields) {
    if (!newFields.any((f) => f.enabled) ||
        newFields.length != fields.length ||
        newFields.asMap().entries.any(
          (e) =>
              e.value.id != fields[e.key].id ||
              e.value.label != fields[e.key].label ||
              e.value.kind != fields[e.key].kind,
        )) {
      throw ArgumentError('Invalid template revision');
    }
    return GarmentTemplate(
      id: id,
      version: version + 1,
      name: name,
      fields: newFields,
    );
  }
}

/// A saved immutable revision; no historical value is changed in place.
class MeasurementRevision {
  MeasurementRevision({
    required this.id,
    required this.tenantId,
    required this.customerId,
    required this.templateId,
    required this.templateVersion,
    required this.basis,
    required this.createdAt,
    required Map<String, int> values,
    required this.notes,
    this.style = const KandooraStyle.empty(),
    this.stitching = const StitchingSelection(services: []),
    this.hasUnknownStyle = false,
    this.catalogueVersion = 1,
  }) : values = Map.unmodifiable(values);

  final String id;
  final String tenantId;
  final String customerId;
  final String templateId;
  final int templateVersion;
  final MeasurementBasis basis;
  final DateTime createdAt;
  final Map<String, int> values;
  final String notes;
  final KandooraStyle style;
  final StitchingSelection stitching;

  /// True when a saved style this app does not know was left out of [style].
  final bool hasUnknownStyle;

  /// Catalogue version in force when this revision was saved.
  final int catalogueVersion;
}

abstract interface class TailoringRepository {
  Future<GarmentTemplate> template(String tenantId);
  Future<void> updateTemplate(String tenantId, GarmentTemplate template);
  Future<StyleCatalogue> catalogue(String tenantId);
  Future<StyleCatalogue> addStyleOption(
    String tenantId,
    String groupId,
    String label,
  );
  Future<List<StitchingService>> stitchingServices(String tenantId);
  Future<List<StitchingService>> updateStitchingServices(
    String tenantId,
    List<StitchingService> services,
  );
  Future<List<MeasurementRevision>> history(
    String tenantId,
    String customerId,
    String templateId,
  );
  Future<MeasurementRevision> save(MeasurementRevision revision);
}
