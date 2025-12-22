import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/models/accounting/contact.dart' as core;
import '../../domain/entities/contact.dart';
import '../../domain/repositories/contact_repository.dart';
import '../datasources/contact_remote_data_source.dart';

class ContactRepositoryImpl implements ContactRepository {
  final ContactRemoteDataSource remoteDataSource;

  ContactRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<Contact>>> getContacts() async {
    try {
      final models = await remoteDataSource.getContacts();
      return Right(models.map((m) => m.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, Contact>> getContact(String id) async {
    // Basic implementation, could be optimized with a direct datasource call
    try {
      final contacts = await remoteDataSource.getContacts();
      final contact = contacts.firstWhere((c) => c.id == id);
      return Right(contact.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Contact not found'));
    }
  }

  @override
  Future<Either<Failure, Contact>> createContact(Contact contact) async {
    try {
      // Note: Using Contact from core models - may need entity conversion
      final model = core.Contact(contactName: contact.name); // TODO: Complete mapping
      final resultModel = await remoteDataSource.createContact(model);
      return Right(resultModel.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, Contact>> updateContact(Contact contact) async {
    try {
      final model = ContactModel.fromEntity(contact);
      final resultModel = await remoteDataSource.updateContact(model);
      return Right(resultModel.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteContact(String id) async {
    try {
      await remoteDataSource.deleteContact(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }
}
