import 'package:shared_preferences/shared_preferences.dart';

enum Pref<T> {
  locale('en');

  final T initial;
  const Pref(this.initial);

  T get value => Preferences.get(this);
  Future set(T val) => Preferences.set(this, val);
}

class Preferences {
  Preferences.internal();
  static final Preferences instance = Preferences.internal();
  factory Preferences() => instance;

  static late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static T get<T>(Pref<T> pref) {
    final value = _prefs.get(pref.name);
    if (value is List) return value.map((i) => '$i').toList() as T;
    return (value as T?) ?? pref.initial;
  }

  static Future<bool> set<T>(Pref<T> pref, T value) {
    return switch (value) {
      final int v => _prefs.setInt(pref.name, v),
      final bool v => _prefs.setBool(pref.name, v),
      final String v => _prefs.setString(pref.name, v),
      final List<String> v => _prefs.setStringList(pref.name, v),
      _ => throw ArgumentError(
        'Unsupported preference type: ${value.runtimeType}',
      ),
    };
  }
}
