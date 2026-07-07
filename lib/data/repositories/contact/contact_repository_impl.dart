import 'package:injectable/injectable.dart';

import '../../../domain/entities/contact.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/repositories/contact/contact_repository.dart';
import '../../datasource/contact/contact_datasource.dart';

@LazySingleton(as: ContactRepository)
class ContactRepositoryImpl implements ContactRepository {
  final ContactDatasource _datasource;

  ContactRepositoryImpl(this._datasource);

  @override
  Future<List<ContactEntity>> getContacts() async {
    final models = await _datasource.getContacts();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<ContactEntity> addContact(String phone, {String? name}) async {
    final user = await _datasource.searchByPhone(phone);
    if (user == null) throw Exception('User not found with phone: $phone');
    final model = await _datasource.addContact(contactId: user.id, name: name);
    return model.toEntity();
  }

  @override
  Future<void> deleteContact(String contactId) =>
      _datasource.deleteContact(contactId);

  @override
  Future<UserEntity?> searchByPhone(String phone) async {
    final model = await _datasource.searchByPhone(phone);
    return model?.toEntity();
  }
}
