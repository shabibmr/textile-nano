import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/contact_model.dart';

@singleton
class ContactRemoteDataSource {
  final Dio _dio;

  ContactRemoteDataSource(this._dio);

  Future<List<ContactModel>> getContacts() async {
    try {
      final response = await _dio.get(ApiConstants.contactsEndpoint);
      return (response.data as List)
          .map((json) => ContactModel.fromJson(json))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch contacts');
    }
  }

  Future<ContactModel> createContact(ContactModel contact) async {
    try {
      final response = await _dio.post(
        ApiConstants.contactsEndpoint,
        data: contact.toJson(),
      );
      return ContactModel.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to create contact');
    }
  }

  Future<ContactModel> updateContact(ContactModel contact) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.contactsEndpoint}/${contact.id}',
        data: contact.toJson(),
      );
      return ContactModel.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to update contact');
    }
  }

  Future<void> deleteContact(String id) async {
    try {
      await _dio.delete('${ApiConstants.contactsEndpoint}/$id');
    } catch (e) {
      throw ServerException('Failed to delete contact');
    }
  }
}
