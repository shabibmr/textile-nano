part of 'contact_bloc.dart';

abstract class ContactEvent extends Equatable {
  const ContactEvent();

  @override
  List<Object?> get props => [];
}

class LoadContactsEvent extends ContactEvent {
  const LoadContactsEvent();
}

class AddContactEvent extends ContactEvent {
  final Contact contact;
  const AddContactEvent(this.contact);

  @override
  List<Object?> get props => [contact];
}

class UpdateContactEvent extends ContactEvent {
  final Contact contact;
  const UpdateContactEvent(this.contact);

  @override
  List<Object?> get props => [contact];
}

class DeleteContactEvent extends ContactEvent {
  final String id;
  const DeleteContactEvent(this.id);

  @override
  List<Object?> get props => [id];
}
