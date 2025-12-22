import 'package:dio/dio.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/models/accounting/contact.dart';

class ContactRemoteDataSource {
  final Dio _dio;

  ContactRemoteDataSource(this._dio);

  Future<List<Contact>> getContacts() async {
    try {
      final response = await _dio.get(ApiConstants.contactsEndpoint);
      return (response.data as List)
          .map((json) => Contact.fromJson(json))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch contacts');
    }
  }

  Future<Contact> createContact(Contact contact) async {
    try {
      final response = await _dio.post(
        ApiConstants.contactsEndpoint,
        data: contact.toJson(),
      );
      return Contact.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to create contact');
    }
  }

  Future<Contact> updateContact(Contact contact) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.contactsEndpoint}/${contact.contactId}',
        data: contact.toJson(),
      );
      return Contact.fromJson(response.data);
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
