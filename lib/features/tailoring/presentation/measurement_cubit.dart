import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../domain/measurements.dart';
import '../domain/kandoora_style.dart';
import '../domain/style_catalogue.dart';
import '../domain/stitching_service.dart';

class MeasurementState {
  const MeasurementState({
    this.template,
    this.catalogue = kandooraCatalogue,
    this.serviceCatalogue = defaultStitchingServices,
    this.history = const [],
    this.draft = const {},
    this.unit = MeasurementUnit.inch,
    this.notes = '',
    this.style = const KandooraStyle.empty(),
    this.stitching = const StitchingSelection(services: []),
    this.errors = const {},
    this.busy = false,
    this.dirty = false,
    this.message,
  });

  final GarmentTemplate? template;
  final StyleCatalogue catalogue;
  final List<StitchingService> serviceCatalogue;
  final List<MeasurementRevision> history;
  final Map<String, String> draft;
  final MeasurementUnit unit;
  final String notes;
  final KandooraStyle style;
  final StitchingSelection stitching;
  final Map<String, String> errors;
  final bool busy;
  final bool dirty;
  final String? message;

  MeasurementState copyWith({
    GarmentTemplate? template,
    StyleCatalogue? catalogue,
    List<StitchingService>? serviceCatalogue,
    List<MeasurementRevision>? history,
    Map<String, String>? draft,
    MeasurementUnit? unit,
    String? notes,
    KandooraStyle? style,
    StitchingSelection? stitching,
    Map<String, String>? errors,
    bool? busy,
    bool? dirty,
    String? message,
  }) => MeasurementState(
    template: template ?? this.template,
    catalogue: catalogue ?? this.catalogue,
    serviceCatalogue: List.unmodifiable(
      serviceCatalogue ?? this.serviceCatalogue,
    ),
    history: List.unmodifiable(history ?? this.history),
    draft: Map.unmodifiable(draft ?? this.draft),
    unit: unit ?? this.unit,
    notes: notes ?? this.notes,
    style: style ?? this.style,
    stitching: stitching ?? this.stitching,
    errors: Map.unmodifiable(errors ?? this.errors),
    busy: busy ?? this.busy,
    dirty: dirty ?? this.dirty,
    message: message,
  );
}

class MeasurementCubit extends Cubit<MeasurementState> {
  MeasurementCubit(
    this.repository, {
    required this.tenantId,
    required this.customerId,
    StyleCatalogue? catalogue,
  }) : super(MeasurementState(catalogue: catalogue ?? kandooraCatalogue));

  final TailoringRepository repository;
  final String tenantId;
  final String customerId;

  Future<void> load() async {
    if (state.busy) return;
    emit(state.copyWith(busy: true));
    try {
      final template = await repository.template(tenantId);
      final catalogue = await repository.catalogue(tenantId);
      final services = await repository.stitchingServices(tenantId);
      final history = await repository.history(
        tenantId,
        customerId,
        template.id,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          template: template,
          catalogue: catalogue,
          serviceCatalogue: services,
          history: history,
          busy: false,
          message: history.any((revision) => revision.hasUnknownStyle)
              ? 'Some saved styles are not recognised and were left out.'
              : null,
        ),
      );
    } catch (_) {
      if (!isClosed)
        emit(
          state.copyWith(
            busy: false,
            message: 'Unable to load measurements. Try again.',
          ),
        );
    }
  }

  void edit(String id, String value) {
    if (state.busy ||
        !(state.template?.activeFields.any((f) => f.id == id) ?? false))
      return;
    final errors = {...state.errors}..remove(id);
    emit(
      state.copyWith(
        draft: {...state.draft, id: value},
        dirty: true,
        errors: errors,
      ),
    );
  }

  void editNotes(String value) {
    if (!state.busy) emit(state.copyWith(notes: value, dirty: true));
  }

  void editStyle(String groupId, String? optionId) {
    if (state.busy || state.template == null) return;
    try {
      if (optionId != null) {
        state.catalogue.validate({groupId: optionId});
      } else if (state.catalogue.groupById(groupId) == null) {
        return;
      }
      final next = state.style.withOptionId(groupId, optionId);
      if (state.style.sameAs(next)) return;
      emit(state.copyWith(style: next, dirty: true));
    } catch (_) {
      // Unknown group or option — ignore to keep the draft valid.
    }
  }

  Future<void> addStyleOption(String groupId, String label) async {
    if (state.busy || state.template == null) return;
    emit(state.copyWith(busy: true));
    try {
      final catalogue = await repository.addStyleOption(
        tenantId,
        groupId,
        label,
      );
      if (isClosed) return;
      final added = catalogue.groupById(groupId)?.options.last;
      emit(
        state.copyWith(
          busy: false,
          catalogue: catalogue,
          style: added == null
              ? state.style
              : state.style.withOptionId(groupId, added.id),
          dirty: added == null ? state.dirty : true,
          message: 'Style option saved.',
        ),
      );
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            busy: false,
            message: 'Could not add that style option.',
          ),
        );
      }
    }
  }

  void addStitching(StitchingService service) {
    if (state.busy) return;
    if (state.stitching.services.any((s) => s.id == service.id)) return;
    emit(
      state.copyWith(
        stitching: state.stitching.withAdded(service),
        dirty: true,
      ),
    );
  }

  void removeStitching(String id) {
    if (state.busy) return;
    emit(state.copyWith(stitching: state.stitching.without(id), dirty: true));
  }

  Future<void> updateServices(List<StitchingService> services) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true));
    try {
      final saved = await repository.updateStitchingServices(
        tenantId,
        services,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          busy: false,
          serviceCatalogue: saved,
          message: 'Stitching prices saved.',
        ),
      );
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            busy: false,
            message: 'Could not save stitching prices.',
          ),
        );
      }
    }
  }

  void changeUnit(MeasurementUnit unit) {
    if (state.busy || unit == state.unit) return;
    final converted = <String, String>{};
    for (final entry in state.draft.entries) {
      if (entry.value.trim().isEmpty) continue;
      final value = parseMeasurement(entry.value, state.unit);
      if (value == null) {
        emit(
          state.copyWith(
            message: 'Correct invalid values before changing units.',
          ),
        );
        return;
      }
      converted[entry.key] = formatMeasurement(value, unit);
    }
    emit(state.copyWith(unit: unit, draft: converted, errors: const {}));
  }

  void usePrevious(MeasurementRevision revision) {
    final template = state.template;
    if (state.busy || template == null || !_matchesScope(revision)) return;
    emit(
      state.copyWith(
        draft: {
          for (final field in template.activeFields)
            if (revision.values.containsKey(field.id))
              field.id: formatMeasurement(
                revision.values[field.id]!,
                state.unit,
              ),
        },
        notes: revision.notes,
        style: revision.style,
        stitching: revision.stitching,
        errors: const {},
        dirty: true,
      ),
    );
  }

  bool _matchesScope(MeasurementRevision revision) =>
      revision.tenantId == tenantId &&
      revision.customerId == customerId &&
      revision.templateId == state.template?.id &&
      revision.basis == MeasurementBasis.finishedGarment;

  void usePreviousStyle(MeasurementRevision revision) {
    if (state.busy ||
        !_matchesScope(revision) ||
        state.style.sameAs(revision.style)) {
      return;
    }
    emit(state.copyWith(style: revision.style, dirty: true));
  }

  Future<void> updateTemplate(List<MeasurementField> fields) async {
    final old = state.template;
    if (state.busy || old == null) return;
    emit(state.copyWith(busy: true));
    try {
      final next = old.revise(fields);
      await repository.updateTemplate(tenantId, next);
      if (isClosed) return;
      emit(
        state.copyWith(
          busy: false,
          template: next,
          draft: {
            for (final field in next.activeFields)
              if (state.draft.containsKey(field.id))
                field.id: state.draft[field.id]!,
          },
          errors: const {},
          message: 'Measurement fields saved.',
        ),
      );
    } catch (_) {
      if (!isClosed)
        emit(
          state.copyWith(
            busy: false,
            message: 'Could not update the template.',
          ),
        );
    }
  }

  Future<void> save() async {
    final template = state.template;
    if (state.busy || template == null || !state.dirty) return;
    final values = <String, int>{};
    final errors = <String, String>{};
    for (final field in template.activeFields) {
      final text = state.draft[field.id]?.trim() ?? '';
      if (text.isEmpty) {
        if (field.required) errors[field.id] = 'Required';
      } else {
        final value = parseMeasurement(text, state.unit);
        if (value == null) {
          errors[field.id] = 'Invalid value';
        } else {
          values[field.id] = value;
        }
      }
    }
    if (errors.isNotEmpty || values.isEmpty) {
      emit(
        state.copyWith(
          errors: errors,
          message: 'Enter valid measurements before saving.',
        ),
      );
      return;
    }
    emit(state.copyWith(busy: true, errors: const {}));
    try {
      state.catalogue.validate(state.style.toValues());
      final revision = await repository.save(
        MeasurementRevision(
          id: const Uuid().v4(),
          tenantId: tenantId,
          customerId: customerId,
          templateId: template.id,
          templateVersion: template.version,
          basis: MeasurementBasis.finishedGarment,
          createdAt: DateTime.now().toUtc(),
          values: values,
          notes: state.notes.trim(),
          style: state.style,
          stitching: state.stitching,
          catalogueVersion: state.catalogue.version,
        ),
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          busy: false,
          dirty: false,
          history: [revision, ...state.history],
          message: 'Measurements saved.',
        ),
      );
    } catch (_) {
      if (!isClosed)
        emit(
          state.copyWith(
            busy: false,
            message: 'Unable to save. Your entries are retained.',
          ),
        );
    }
  }
}
