import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/contact.dart';
import '../../domain/repositories/contact_repository.dart';

class MockContactsRepository implements ContactRepository {
  final List<Contact> _contacts = [
    const Contact(
      id: '1',
      name: 'John Doe',
      email: 'john@example.com',
      phone: '1234567890',
      type: ContactType.customer,
      address: '123 Main St',
      city: 'New York',
    ),
    const Contact(
      id: '2',
      name: 'Jane Smith',
      email: 'jane@example.com',
      phone: '0987654321',
      type: ContactType.supplier,
      address: '456 Elm St',
      city: 'Los Angeles',
    ),
  ];

  @override
  Future<Either<Failure, List<Contact>>> getContacts() async {
    await Future.delayed(const Duration(seconds: 1));
    return Right(_contacts);
  }

  @override
  Future<Either<Failure, Contact>> getContact(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      final contact = _contacts.firstWhere((c) => c.id == id);
      return Right(contact);
    } catch (e) {
      return Left(ServerFailure('Contact not found'));
    }
  }

  @override
  Future<Either<Failure, Contact>> createContact(Contact contact) async {
    await Future.delayed(const Duration(seconds: 1));
    final newContact = Contact(
      id: const Uuid().v4(),
      name: contact.name,
      type: contact.type,
      email: contact.email,
      phone: contact.phone,
      address: contact.address,
      city: contact.city,
      taxId: contact.taxId,
      outstandingBalance: contact.outstandingBalance,
    );
    _contacts.add(newContact);
    return Right(newContact);
  }

  @override
  Future<Either<Failure, Contact>> updateContact(Contact contact) async {
    await Future.delayed(const Duration(seconds: 1));
    final index = _contacts.indexWhere((c) => c.id == contact.id);
    if (index != -1) {
      _contacts[index] = contact;
      return Right(contact);
    }
    return Left(ServerFailure('Contact not found'));
  }

  @override
  Future<Either<Failure, void>> deleteContact(String id) async {
    await Future.delayed(const Duration(seconds: 1));
    _contacts.removeWhere((c) => c.id == id);
    return const Right(null);
  }
}
