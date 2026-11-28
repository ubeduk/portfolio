import 'package:shared_preferences/shared_preferences.dart';

class SupabaseConfig {
  static const String envUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://ekpunagyrwmrgnumrsei.supabase.co',
  );

  static const String envAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_KFzzFA1iCHpjnNS3N-zmDA_m7lq2ehf',
  );

  static const String _urlKey = 'supabase_url';
  static const String _anonKeyKey = 'supabase_anon_key';

  static Future<({String url, String anonKey})> load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUrl = prefs.getString(_urlKey);
    final savedKey = prefs.getString(_anonKeyKey);
    if (savedUrl != null && savedUrl.isNotEmpty && savedKey != null && savedKey.isNotEmpty) {
      return (url: savedUrl, anonKey: savedKey);
    }
    return (url: envUrl, anonKey: envAnonKey);
  }

  static Future<void> save({required String url, required String anonKey}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_urlKey, url.trim());
    await prefs.setString(_anonKeyKey, anonKey.trim());
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_urlKey);
    await prefs.remove(_anonKeyKey);
  }
}
