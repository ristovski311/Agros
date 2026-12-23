import 'package:agros/classes/models/profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'database.dart';

extension ProfilesDB on Database {
  SupabaseQueryBuilder get profiles => client.from('profile');

  Future<Profile?> fetchProfileFromID(String id) async {
    final row = await profiles.select().eq('id', id).maybeSingle();
    return row == null ? null : Profile.fromJson(row, row['id'] as String);
  }

  Future<bool> isUsernameAvailable(String username) async {
    final result = await client.rpc(
      'is_username_available',
      params: {'p_username': username},
    );
    return result == true;
  }

  Future<void> updateProfile(Profile profile) async {
    await profiles.update(profile.toJson()).eq('id', profile.id!);
  }
}
