import '../../domain/entities/contact.dart' as entity;
import '../../../../core/models/accounting/contact.dart' as core;

class ContactMapper {
  static entity.Contact fromCore(core.Contact contact) {
    return entity.Contact(
      id: contact.contactId?.toString() ?? '',
      name: contact.contactName ?? '',
      type: _mapType(contact.contactType),
      email: contact.email,
      phone: contact.phone,
      taxId: contact.gstin,
    );
  }

  static core.Contact toCore(entity.Contact contact) {
    return core.Contact(
      contactId: int.tryParse(contact.id),
      contactName: contact.name,
      contactType: _mapTypeToCore(contact.type),
      email: contact.email,
      phone: contact.phone,
      gstin: contact.taxId,
    );
  }

  static entity.ContactType _mapType(core.ContactType type) {
    switch (type) {
      case core.ContactType.customer:
        return entity.ContactType.customer;
      case core.ContactType.vendor:
        return entity.ContactType.supplier;
      case core.ContactType.both:
        return entity.ContactType.customer; // Default to customer
    }
  }

  static core.ContactType _mapTypeToCore(entity.ContactType type) {
    switch (type) {
      case entity.ContactType.customer:
        return core.ContactType.customer;
      case entity.ContactType.supplier:
        return core.ContactType.vendor;
      case entity.ContactType.lead:
        return core.ContactType.customer;
    }
  }
}
