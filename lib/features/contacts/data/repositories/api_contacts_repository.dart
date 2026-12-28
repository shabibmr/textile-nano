import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/contact.dart';
import '../../domain/repositories/contact_repository.dart';

class ApiContactsRepository implements ContactRepository {
  final Dio _dio;

  ApiContactsRepository(this._dio);

  @override
  Future<Either<Failure, List<Contact>>> getContacts() async {
    try {
      final response = await _dio.get('/contacts');
      final rows = response.data as List;
      return Right(rows.map((row) => _contact(Map<String, dynamic>.from(row))).toList());
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, Contact>> getContact(String id) async {
    try {
      final response = await _dio.get('/contacts/$id');
      return Right(_contact(Map<String, dynamic>.from(response.data)));
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, Contact>> createContact(Contact contact) async {
    try {
      final response = await _dio.post('/contacts', data: _body(contact));
      return Right(_contact(Map<String, dynamic>.from(response.data)));
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, Contact>> updateContact(Contact contact) async {
    try {
      final response = await _dio.put('/contacts/${contact.id}', data: _body(contact));
      return Right(_contact(Map<String, dynamic>.from(response.data)));
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteContact(String id) async {
    try {
      await _dio.delete('/contacts/$id');
      return const Right(null);
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  Map<String, dynamic> _body(Contact contact) {
    return {
      'contact_name': contact.name,
      'contact_type': contact.type == ContactType.supplier ? 'Vendor' : 'Customer',
      'email': contact.email,
      'phone': contact.phone,
      'gstin': contact.taxId,
    };
  }

  Contact _contact(Map<String, dynamic> json) {
    final type = '${json['contact_type'] ?? ''}'.toLowerCase();
    return Contact(
      id: '${json['contact_id']}',
      name: '${json['contact_name'] ?? ''}',
      type: type == 'vendor' ? ContactType.supplier : ContactType.customer,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      taxId: json['gstin'] as String?,
    );
  }
}
