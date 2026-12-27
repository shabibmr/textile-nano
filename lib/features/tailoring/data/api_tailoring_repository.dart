import 'package:dio/dio.dart';

import '../domain/kandoora_style.dart';
import '../domain/measurements.dart';
import '../domain/stitching_service.dart';

/// Saves customer measurements on the server. Field settings have no server
/// storage yet, so template changes last only until the app restarts.
class ApiTailoringRepository implements TailoringRepository {
  ApiTailoringRepository(this._dio);

  final Dio _dio;
  final _templates = <String, GarmentTemplate>{};

  @override
  Future<GarmentTemplate> template(String tenantId) async =>
      _templates.putIfAbsent(tenantId, GarmentTemplate.kandoora);

  @override
  Future<void> updateTemplate(String tenantId, GarmentTemplate template) async {
    _templates[tenantId] = template;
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
    // The server matches these labels to work order measurement points.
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
              (s) => {
                'id': s['id'],
                'name': s['name'],
                'base_price': s['basePrice'],
                'description': s['description'],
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
    final known = {
      for (final entry in saved.entries)
        if (KandooraStyleGroup.values.any(
          (group) =>
              group.id == entry.key &&
              group.options.any((option) => option.id == entry.value),
        ))
          entry.key: entry.value,
    };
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
      style: KandooraStyle.fromValues(known),
      hasUnknownStyle: known.length != saved.length,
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
