import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

@lazySingleton
class StorageDatasource {
  final SupabaseClient _client;

  StorageDatasource(this._client);

  String get _userId => _client.auth.currentUser!.id;

  Future<String> uploadAvatar(File file) async {
    final ext = file.path.split('.').last.toLowerCase();
    final path = '$_userId/avatar.$ext';

    await _client.storage.from('avatars').upload(
      path,
      file,
      fileOptions: const FileOptions(upsert: true),
    );

    return _client.storage.from('avatars').getPublicUrl(path);
  }

  Future<String> uploadMessageMedia(File file, String conversationId) async {
    final ext = file.path.split('.').last.toLowerCase();
    final name = '${DateTime.now().millisecondsSinceEpoch}.$ext';
    final path = '$conversationId/$name';

    await _client.storage.from('media').upload(path, file);

    return _client.storage.from('media').getPublicUrl(path);
  }
}
