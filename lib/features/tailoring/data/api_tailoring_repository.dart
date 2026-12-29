import 'package:dio/dio.dart';

import '../domain/kandoora_style.dart';
import '../domain/measurements.dart';
import '../domain/stitching_service.dart';
import '../domain/style_catalogue.dart';

/// Shop-wide Kandoora setup and per-customer measurement revisions.
///
/// The server keeps one setup for the shop. [tenantId] is accepted so the
/// repository matches the preview adapter used in tests.
class ApiTailoringRepository implements TailoringRepository {
  ApiTailoringRepository(this._dio);

  final Dio _dio;
  _KandooraSetup? _setup;

  Future<_KandooraSetup> _load() async {
    if (_setup != null) return _setup!;
    final response = await _dio.get('/tailoring/kandoora');
    return _setup = _KandooraSetup.parse(response.data);
  }

  @override
  Future<GarmentTemplate> template(String tenantId) async =>
      (await _load()).template;

  @override
  Future<void> updateTemplate(String tenantId, GarmentTemplate template) async {
    final current = await _load();
    if (template.id != current.template.id ||
        template.version != current.template.version + 1) {
      throw StateError('Template changed. Reopen the editor.');
    }
    final response = await _dio.put(
      '/tailoring/kandoora',
      data: {
        'field_version': template.version,
        'fields': [
          for (final field in template.fields)
            {
              'id': field.id,
              'enabled': field.enabled,
              'required': field.required,
            },
        ],
      },
    );
    _setup = _KandooraSetup.parse(response.data);
  }

  @override
  Future<StyleCatalogue> catalogue(String tenantId) async =>
      (await _load()).catalogue;

  @override
  Future<StyleCatalogue> addStyleOption(
    String tenantId,
    String groupId,
    String label,
  ) async {
    final response = await _dio.post(
      '/tailoring/kandoora/options',
      data: {'group_id': groupId, 'label': label},
    );
    _setup = _KandooraSetup.parse(response.data);
    return _setup!.catalogue;
  }

  @override
  Future<List<StitchingService>> stitchingServices(String tenantId) async =>
      (await _load()).stitching;

  @override
  Future<List<StitchingService>> updateStitchingServices(
    String tenantId,
    List<StitchingService> services,
  ) async {
    final current = await _load();
    final response = await _dio.put(
      '/tailoring/kandoora',
      data: {
        'stitching_version': current.stitchingVersion + 1,
        'stitching': [
          for (final service in services)
            {
              'id': service.id,
              'name': service.name,
              'base_price': service.basePrice,
              'description': service.description,
            },
        ],
      },
    );
    _setup = _KandooraSetup.parse(response.data);
    return _setup!.stitching;
  }

  @override
  Future<List<MeasurementRevision>> history(
    String tenantId,
    String customerId,
    String templateId,
  ) async {
    final response = await _dio.get('/contacts/$customerId/measurements');
    return [
      for (final row in response.data as List)
        if (row['template_id'] == templateId)
          _revision(tenantId, customerId, Map<String, dynamic>.from(row)),
    ];
  }

  @override
  Future<MeasurementRevision> save(MeasurementRevision revision) async {
    final labels = {
      for (final field in (await template(revision.tenantId)).fields)
        field.id: field.label,
    };
    final response = await _dio.post(
      '/contacts/${revision.customerId}/measurements',
      data: {
        'id': revision.id,
        'template_id': revision.templateId,
        'template_version': revision.templateVersion,
        'catalogue_version': revision.catalogueVersion,
        'values': [
          for (final entry in revision.values.entries)
            {
              'field_id': entry.key,
              'label': labels[entry.key],
              'micrometres': entry.value,
            },
        ],
        'style': revision.style.toValues(),
        'stitching': revision.stitching
            .toJson()['services']
            .map(
              (service) => {
                'id': service['id'],
                'name': service['name'],
                'base_price': service['basePrice'],
                'description': service['description'],
              },
            )
            .toList(),
        'notes': revision.notes,
      },
    );
    return _revision(
      revision.tenantId,
      revision.customerId,
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  MeasurementRevision _revision(
    String tenantId,
    String customerId,
    Map<String, dynamic> json,
  ) {
    final saved = Map<String, String>.from(json['style'] as Map);
    final kept = <String, String>{};
    var unknown = false;
    for (final entry in saved.entries) {
      final groups = KandooraStyleGroup.values.where(
        (group) => group.id == entry.key,
      );
      if (groups.isEmpty) {
        unknown = true;
        continue;
      }
      final builtIn = groups.first.options.any(
        (option) => option.id == entry.value,
      );
      final custom = RegExp(r'^custom_[a-z0-9_]{1,32}$').hasMatch(entry.value);
      if (builtIn || custom) {
        kept[entry.key] = entry.value;
      } else {
        unknown = true;
      }
    }
    return MeasurementRevision(
      id: json['id'] as String,
      tenantId: tenantId,
      customerId: customerId,
      templateId: json['template_id'] as String,
      templateVersion: json['template_version'] as int,
      basis: MeasurementBasis.finishedGarment,
      createdAt: DateTime.parse(json['created_at'] as String),
      values: {
        for (final row in json['values'] as List)
          row['field_id'] as String: row['micrometres'] as int,
      },
      notes: json['notes'] as String,
      style: KandooraStyle.fromValues(kept),
      hasUnknownStyle: unknown,
      catalogueVersion: json['catalogue_version'] as int? ?? 1,
      stitching: StitchingSelection(
        services: [
          for (final row in json['stitching'] as List)
            StitchingService(
              id: row['id'] as String,
              name: row['name'] as String,
              basePrice: row['base_price'] as int,
              description: row['description'] as String? ?? '',
            ),
        ],
      ),
    );
  }
}

class _KandooraSetup {
  _KandooraSetup({
    required this.template,
    required this.catalogue,
    required this.stitchingVersion,
    required this.stitching,
  });

  final GarmentTemplate template;
  final StyleCatalogue catalogue;
  final int stitchingVersion;
  final List<StitchingService> stitching;

  static _KandooraSetup parse(Object? body) {
    final json = Map<String, dynamic>.from(body as Map);
    final builtin = GarmentTemplate.kandoora();
    final rows = [
      for (final row in json['fields'] as List)
        Map<String, dynamic>.from(row as Map),
    ];
    if (rows.length != builtin.fields.length ||
        rows.indexed.any(
          (entry) => entry.$2['id'] != builtin.fields[entry.$1].id,
        )) {
      throw const FormatException('Unexpected Kandoora fields.');
    }
    final template = GarmentTemplate(
      id: 'kandoora',
      version: json['field_version'] as int,
      name: 'Kandoora',
      fields: [
        for (final (index, row) in rows.indexed)
          builtin.fields[index].copyWith(
            enabled: row['enabled'] == true,
            required: row['required'] == true,
          ),
      ],
    );
    var catalogue = StyleCatalogue(
      id: 'kandoora',
      version: json['catalogue_version'] as int,
      name: 'Kandoora',
      groups: kandooraCatalogue.groups,
    );
    for (final row in json['custom_options'] as List) {
      final option = Map<String, dynamic>.from(row as Map);
      catalogue = catalogue.withOption(
        StyleOption(
          groupId: option['group_id'] as String,
          id: option['id'] as String,
          label: option['label'] as String,
          custom: true,
        ),
        version: catalogue.version,
      );
    }
    return _KandooraSetup(
      template: template,
      catalogue: catalogue,
      stitchingVersion: json['stitching_version'] as int,
      stitching: [
        for (final row in json['stitching'] as List)
          StitchingService(
            id: row['id'] as String,
            name: row['name'] as String,
            basePrice: row['base_price'] as int,
            description: row['description'] as String? ?? '',
          ),
      ],
    );
  }
}
