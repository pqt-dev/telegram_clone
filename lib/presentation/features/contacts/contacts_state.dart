import '../../../domain/entities/contact.dart';

sealed class ContactsState {
  const ContactsState();
}

final class ContactsInitial extends ContactsState {
  const ContactsInitial();
}

final class ContactsLoading extends ContactsState {
  const ContactsLoading();
}

final class ContactsLoaded extends ContactsState {
  final List<ContactEntity> contacts;
  const ContactsLoaded(this.contacts);
}

final class ContactsError extends ContactsState {
  final String message;
  const ContactsError(this.message);
}
