import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

class BackendService {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const publicKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  static SupabaseClient? _testClient;
  static bool get configured =>
      _testClient != null || (url.isNotEmpty && publicKey.isNotEmpty);
  static SupabaseClient get client => _testClient ?? Supabase.instance.client;
  static User? get currentUser => configured ? client.auth.currentUser : null;
  static bool get signedIn => currentUser != null;

  @visibleForTesting
  static set clientForTesting(SupabaseClient? value) => _testClient = value;

  static Future<void> initialize() async {
    if (configured) {
      await Supabase.initialize(url: url, publishableKey: publicKey);
    }
  }

  static String requireUser() {
    final user = currentUser;
    if (user == null) {
      throw StateError('Please sign in to access your saved records.');
    }
    return user.id;
  }
}
