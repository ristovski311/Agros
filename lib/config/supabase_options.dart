import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseOptions {
  const SupabaseOptions._();

  static const envFile = '.env';

  static String get url => _require('SUPABASE_URL');
  static String get publishableKey => _require('SUPABASE_PUBLISHABLE_KEY');
  static String get authEmailDomain =>
      dotenv.maybeGet('AUTH_EMAIL_DOMAIN') ?? 'users.agros.app';

  static Future<void> load() => dotenv.load(fileName: envFile);

  static String _require(String key) {
    final value = dotenv.maybeGet(key);
    if (value == null || value.isEmpty) {
      throw StateError('Missing $key in $envFile');
    }
    return value;
  }
}
