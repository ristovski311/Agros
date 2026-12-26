import 'package:agros/config/supabase_options.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

export 'comments.dart';
export 'posts.dart';
export 'profiles.dart';
export 'storage.dart';
export 'tags.dart';

class Database with ChangeNotifier {
  Database.internal();
  static final Database instance = Database.internal();
  factory Database() => instance;

  SupabaseClient get client => Supabase.instance.client;

  Future<void> init() async {
    await SupabaseOptions.load();
    await Supabase.initialize(
      url: SupabaseOptions.url,
      publishableKey: SupabaseOptions.publishableKey,
    );
  }
}
