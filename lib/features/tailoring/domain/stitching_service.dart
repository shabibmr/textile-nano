/// A simple stitching service that can be attached to a measurement revision.
/// Prices are stored in the smallest currency unit (e.g. fils/cents) for precision.
/// This is non-financial for now — no ledger posting.
class StitchingService {
  const StitchingService({
    required this.id,
    required this.name,
    required this.basePrice,
    this.description = '',
  });

  final String id;
  final String name;
  final int basePrice; // smallest currency unit
  final String description;

  StitchingService copyWith({String? name, int? basePrice, String? description}) =>
      StitchingService(
        id: id,
        name: name ?? this.name,
        basePrice: basePrice ?? this.basePrice,
        description: description ?? this.description,
      );
}

/// Snapshot of services selected for a specific revision.
class StitchingSelection {
  const StitchingSelection({required this.services});

  final List<StitchingService> services;

  int get totalPrice => services.fold(0, (sum, s) => sum + s.basePrice);

  bool get isEmpty => services.isEmpty;

  StitchingSelection withAdded(StitchingService service) =>
      StitchingSelection(services: [...services, service]);

  StitchingSelection without(String id) =>
      StitchingSelection(services: services.where((s) => s.id != id).toList());

  Map<String, dynamic> toJson() => {
    'services': services.map((s) => {
      'id': s.id,
      'name': s.name,
      'basePrice': s.basePrice,
      'description': s.description,
    }).toList(),
  };
}

/// Default catalogue of common stitching services for the preview.
const defaultStitchingServices = <StitchingService>[
  StitchingService(id: 'basic', name: 'Basic stitching', basePrice: 5000),
  StitchingService(id: 'premium', name: 'Premium stitching', basePrice: 12000),
  StitchingService(id: 'embroidery', name: 'Embroidery add-on', basePrice: 8000),
];
