import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/repositories/contact/contact_repository.dart';
import 'contacts_state.dart';

@injectable
class ContactsCubit extends Cubit<ContactsState> {
  final ContactRepository _repo;

  ContactsCubit(this._repo) : super(const ContactsInitial());

  Future<void> loadContacts() async {
    emit(const ContactsLoading());
    try {
      final contacts = await _repo.getContacts();
      emit(ContactsLoaded(contacts));
    } catch (e) {
      emit(ContactsError(e.toString()));
    }
  }

  Future<void> addContact(String phone, {String? name}) async {
    try {
      await _repo.addContact(phone, name: name);
      await loadContacts();
    } catch (e) {
      emit(ContactsError(e.toString()));
    }
  }

  Future<void> deleteContact(String contactId) async {
    try {
      await _repo.deleteContact(contactId);
      await loadContacts();
    } catch (e) {
      emit(ContactsError(e.toString()));
    }
  }
}
