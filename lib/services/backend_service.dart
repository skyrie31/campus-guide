import 'package:supabase_flutter/supabase_flutter.dart';

class BackendService {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const publicKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  static bool get configured => url.isNotEmpty && publicKey.isNotEmpty;
  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() async {
    if (configured) {
      await Supabase.initialize(url: url, publishableKey: publicKey);
    }
  }

  static String requireUser() {
    final user = client.auth.currentUser;
    if (user == null) {
      throw StateError('Please sign in to access your saved records.');
    }
    return user.id;
  }
}
