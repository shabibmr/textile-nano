import '../domain/measurements.dart';

/// Development-only adapter. Data is never persisted or sent to a server.
/// Replace this with authenticated MySQL-backed API access after integration.
class PreviewTailoringRepository implements TailoringRepository {
  final _templates = <String, GarmentTemplate>{};
  final _records = <MeasurementRevision>[];

  void _requireTenant(String tenantId) {
    if (tenantId.trim().isEmpty) throw ArgumentError('Tenant is required');
  }

  @override
  Future<GarmentTemplate> template(String tenantId) async {
    _requireTenant(tenantId);
    return _templates.putIfAbsent(tenantId, GarmentTemplate.kandoora);
  }

  @override
  Future<void> updateTemplate(String tenantId, GarmentTemplate template) async {
    _requireTenant(tenantId);
    final current = await this.template(tenantId);
    if (template.id != current.id ||
        template.version != current.version + 1) {
      throw StateError('Template changed. Reopen the editor.');
    }
    _templates[tenantId] = current.revise(template.fields);
  }

  @override
  Future<List<MeasurementRevision>> history(
    String tenantId, String customerId, String templateId,
  ) async {
    _requireTenant(tenantId);
    return List.unmodifiable(_records.reversed.where((record) =>
      record.tenantId == tenantId &&
      record.customerId == customerId &&
      record.templateId == templateId));
  }

  @override
  Future<MeasurementRevision> save(MeasurementRevision revision) async {
    _requireTenant(revision.tenantId);
    final current = await template(revision.tenantId);
    if (revision.customerId.trim().isEmpty || revision.templateId != current.id ||
        revision.templateVersion != current.version ||
        revision.basis != MeasurementBasis.finishedGarment) {
      throw StateError('Invalid or outdated measurement scope');
    }
    final active = {for (final field in current.activeFields) field.id: field};
    if (revision.values.entries.any((e) =>
        !active.containsKey(e.key) || e.value <= 0 || e.value > 10000000) ||
        active.values.any((field) =>
          field.required && !revision.values.containsKey(field.id))) {
      throw StateError('Invalid measurements');
    }
    if (_records.any((record) => record.id == revision.id)) {
      throw StateError('Duplicate measurement revision');
    }
    _records.add(revision);
    return revision;
  }
}
