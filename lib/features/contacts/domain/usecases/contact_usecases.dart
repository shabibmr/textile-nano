import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/contact.dart';
import '../repositories/contact_repository.dart';

class GetContacts {
  final ContactRepository repository;

  GetContacts(this.repository);

  Future<Either<Failure, List<Contact>>> call() async {
    return await repository.getContacts();
  }
}

class CreateContact {
  final ContactRepository repository;

  CreateContact(this.repository);

  Future<Either<Failure, Contact>> call(Contact contact) async {
    return await repository.createContact(contact);
  }
}

class UpdateContact {
  final ContactRepository repository;

  UpdateContact(this.repository);

  Future<Either<Failure, Contact>> call(Contact contact) async {
    return await repository.updateContact(contact);
  }
}

class DeleteContact {
  final ContactRepository repository;

  DeleteContact(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.deleteContact(id);
  }
}
