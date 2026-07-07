import 'package:injectable/injectable.dart';

@lazySingleton
class AppConfig {
  const AppConfig();

  // TODO: Replace with your actual Supabase project URL
  String get supabaseUrl => const String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://qjanynnhwrintvopjenx.supabase.co',
  );

  String get supabaseAnonKey => const String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_QwOGEpFHHvP5JhOmySNJ9w_b7qapi1G',
  );

  String get apiKey => '';
  String get baseUrl => 'https://api.example.com';
}
