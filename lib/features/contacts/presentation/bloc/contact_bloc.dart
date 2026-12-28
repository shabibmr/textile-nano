import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/contact.dart';
import '../../domain/usecases/contact_usecases.dart';

part 'contact_event.dart';
part 'contact_state.dart';

class ContactBloc extends Bloc<ContactEvent, ContactState> {
  final GetContacts getContacts;
  final CreateContact createContact;
  final UpdateContact updateContact;
  final DeleteContact deleteContact;

  /// The contact returned by the last successful create.
  ///
  /// A reload replaces [ContactLoaded] immediately afterwards, so callers that
  /// opened the create form read this instead of guessing from the new list.
  Contact? createdContact;
  int createdContactVersion = 0;
  int createFailureVersion = 0;

  ContactBloc({
    required this.getContacts,
    required this.createContact,
    required this.updateContact,
    required this.deleteContact,
  }) : super(ContactInitial()) {
    on<LoadContactsEvent>(_onLoadContacts);
    on<AddContactEvent>(_onAddContact);
    on<UpdateContactEvent>(_onUpdateContact);
    on<DeleteContactEvent>(_onDeleteContact);
  }

  Future<void> _onLoadContacts(
    LoadContactsEvent event,
    Emitter<ContactState> emit,
  ) async {
    emit(ContactLoading());
    final result = await getContacts();
    result.fold(
      (failure) => emit(ContactError(failure.message)),
      (contacts) => emit(ContactLoaded(contacts: contacts)),
    );
  }

  Future<void> _onAddContact(
    AddContactEvent event,
    Emitter<ContactState> emit,
  ) async {
    final result = await createContact(event.contact);
    result.fold(
      (failure) {
        createFailureVersion += 1;
        emit(ContactError(failure.message));
      },
      (saved) {
        createdContact = saved;
        createdContactVersion += 1;
        final existing = state is ContactLoaded
            ? (state as ContactLoaded).contacts
            : const <Contact>[];
        emit(
          ContactLoaded(
            contacts: [
              ...existing.where((contact) => contact.id != saved.id),
              saved,
            ],
          ),
        );
        add(const LoadContactsEvent());
      },
    );
  }

  Future<void> _onUpdateContact(
    UpdateContactEvent event,
    Emitter<ContactState> emit,
  ) async {
    final result = await updateContact(event.contact);
    result.fold(
      (failure) => emit(ContactError(failure.message)),
      (_) => add(const LoadContactsEvent()),
    );
  }

  Future<void> _onDeleteContact(
    DeleteContactEvent event,
    Emitter<ContactState> emit,
  ) async {
    final result = await deleteContact(event.id);
    result.fold(
      (failure) => emit(ContactError(failure.message)),
      (_) => add(const LoadContactsEvent()),
    );
  }
}
