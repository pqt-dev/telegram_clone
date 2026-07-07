import '../../entities/contact.dart';
import '../../entities/user.dart';

abstract class ContactRepository {
  Future<List<ContactEntity>> getContacts();
  Future<ContactEntity> addContact(String phone, {String? name});
  Future<void> deleteContact(String contactId);
  Future<UserEntity?> searchByPhone(String phone);
}
