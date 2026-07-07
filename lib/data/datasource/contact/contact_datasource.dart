import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/contact/contact_model.dart';
import '../../models/user/user_model.dart';

@lazySingleton
class ContactDatasource {
  final SupabaseClient _client;

  ContactDatasource(this._client);

  String get _userId => _client.auth.currentUser!.id;

  Future<List<ContactModel>> getContacts() async {
    final data = await _client
        .from('contacts')
        .select('*, profiles!contact_id(*)')
        .eq('owner_id', _userId)
        .order('created_at', ascending: true);

    return data.map(ContactModel.fromJson).toList();
  }

  Future<ContactModel> addContact({
    required String contactId,
    String? name,
  }) async {
    final data = await _client
        .from('contacts')
        .insert({
          'owner_id': _userId,
          'contact_id': contactId,
          'name': name,
        })
        .select('*, profiles!contact_id(*)')
        .single();

    return ContactModel.fromJson(data);
  }

  Future<void> deleteContact(String contactId) async {
    await _client
        .from('contacts')
        .delete()
        .eq('owner_id', _userId)
        .eq('id', contactId);
  }

  Future<UserModel?> searchByPhone(String phone) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('phone', phone)
        .maybeSingle();

    return data != null ? UserModel.fromJson(data) : null;
  }
}
