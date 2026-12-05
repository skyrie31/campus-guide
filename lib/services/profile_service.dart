import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'backend_service.dart';

const profileAvatarBucket = 'campus-profile-avatars';
const maxAvatarBytes = 2097152;
const logoutTitle = 'Log out of CampusGuide?';
const logoutMessage =
    'Are you sure you want to log out? Your saved locations, procedures, and personal notes will remain in your account.';

class StudentProfile {
  final String userId, fullName, displayName;
  final String? avatarPath, updatedAt;
  const StudentProfile(
    this.userId, {
    this.fullName = '',
    this.displayName = '',
    this.avatarPath,
    this.updatedAt,
  });
  factory StudentProfile.json(Map<String, dynamic> row) => StudentProfile(
    row['user_id'],
    fullName: row['full_name'] ?? '',
    displayName: row['display_name'] ?? '',
    avatarPath: row['avatar_path'],
    updatedAt: row['updated_at'],
  );
}

class ProfileState {
  final StudentProfile? profile;
  final Uint8List? avatar;
  final String? email, error;
  final bool loading;
  const ProfileState({
    this.profile,
    this.avatar,
    this.email,
    this.error,
    this.loading = false,
  });
  String get name => profile?.displayName.isNotEmpty == true
      ? profile!.displayName
      : profile?.fullName.isNotEmpty == true
      ? profile!.fullName
      : (email ?? BackendService.currentUser?.email ?? 'Your account')
            .split('@')
            .first;
  String get initials => name
      .trim()
      .split(RegExp(r'\s+'))
      .take(2)
      .map((s) => s.isEmpty ? '' : String.fromCharCodes(s.runes.take(1)))
      .join()
      .toUpperCase();
}

class ProfileService {
  static final state = ValueNotifier<ProfileState>(const ProfileState());
  static SupabaseClient? _bound;
  static StreamSubscription<AuthState>? _subscription;
  static int _version = 0;
  static String? _owner;
  static void bind() {
    if (!BackendService.ready || identical(_bound, BackendService.client)) {
      return;
    }
    unawaited(_subscription?.cancel());
    _bound = BackendService.client;
    clear();
    _subscription = _bound!.auth.onAuthStateChange.listen(
      (event) {
        if (event.event == AuthChangeEvent.initialSession) return;
        final id = BackendService.signedIn ? event.session?.user.id : null;
        if (id != _owner) clear();
        if (id != null) unawaited(Future.microtask(refresh));
      },
      onError: (Object _) {
        clear();
      },
    );
  }

  static void clear() {
    final previous = state.value.avatar;
    if (previous != null) {
      PaintingBinding.instance.imageCache.evict(MemoryImage(previous));
    }
    _version++;
    _owner = null;
    state.value = const ProfileState();
  }

  static Future<void> refresh() async {
    if (!BackendService.signedIn) {
      clear();
      return;
    }
    final id = BackendService.requireUser(), ticket = ++_version;
    _owner = id;
    final previous = state.value;
    state.value = ProfileState(
      profile: previous.profile?.userId == id ? previous.profile : null,
      avatar: previous.profile?.userId == id ? previous.avatar : null,
      email: BackendService.currentUser?.email,
      loading: true,
    );
    try {
      final response = await BackendService.client.auth.getUser();
      if (response.user?.id != id || response.user?.emailConfirmedAt == null) {
        throw StateError('Please sign in again.');
      }
      final row = await BackendService.client
          .from('profiles')
          .select()
          .eq('user_id', id)
          .maybeSingle();
      final profile = row == null
          ? StudentProfile(id)
          : StudentProfile.json(row);
      Uint8List? image;
      String? warning;
      if (profile.avatarPath != null) {
        ownPath(id, profile.avatarPath!);
        try {
          image = await BackendService.client.storage
              .from(profileAvatarBucket)
              .download(profile.avatarPath!);
        } catch (_) {
          warning = 'Your avatar could not be loaded. Refresh to retry.';
        }
      }
      if (ticket == _version && BackendService.currentUser?.id == id) {
        final previous = state.value.avatar;
        if (previous != null && !identical(previous, image)) {
          PaintingBinding.instance.imageCache.evict(MemoryImage(previous));
        }
        state.value = ProfileState(
          profile: profile,
          avatar: image,
          email: response.user!.email,
          error: warning,
        );
      }
    } catch (e) {
      if (ticket != _version || BackendService.currentUser?.id != id) return;
      final missing =
          e is PostgrestException && ['PGRST205', '42P01'].contains(e.code);
      state.value = ProfileState(
        email: BackendService.currentUser?.email,
        error: missing
            ? 'Private profiles are awaiting approved backend setup. Account security and logout remain available.'
            : 'Your profile could not be loaded. Refresh to retry.',
      );
    }
  }

  static Future<void> requireOwner(String id) async {
    if (BackendService.requireUser() != id) {
      throw StateError('Your account changed. Sign in again.');
    }
    final user = (await BackendService.client.auth.getUser()).user;
    if (user?.id != id ||
        user?.emailConfirmedAt == null ||
        BackendService.currentUser?.id != id) {
      throw StateError('Your account changed. Sign in again.');
    }
  }

  static void validateNames(String full, String display) {
    if (full.trim().isEmpty ||
        full.trim().runes.length > 100 ||
        display.trim().runes.length > 100 ||
        RegExp(r'[\x00-\x1f\x7f]').hasMatch(full + display)) {
      throw const FormatException(
        'Enter a full name and use no more than 100 characters per name.',
      );
    }
  }

  static String imageType(Uint8List bytes) {
    if (bytes.isEmpty || bytes.length > maxAvatarBytes) {
      throw const FormatException('Choose an image no larger than 2 MB.');
    }
    if (bytes.length >= 8 &&
        listEquals(bytes.sublist(0, 8), [137, 80, 78, 71, 13, 10, 26, 10])) {
      return 'png';
    }
    if (bytes.length >= 3 &&
        bytes[0] == 255 &&
        bytes[1] == 216 &&
        bytes[2] == 255) {
      return 'jpg';
    }
    if (bytes.length >= 12 &&
        String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
      return 'webp';
    }
    throw const FormatException('Choose a valid JPEG, PNG or WebP image.');
  }

  static Future<String> validateImage(Uint8List bytes) async {
    final type = imageType(bytes),
        buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    try {
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      try {
        if (descriptor.width > 4096 || descriptor.height > 4096) {
          throw const FormatException(
            'Choose an image at most 4096 × 4096 pixels.',
          );
        }
      } finally {
        descriptor.dispose();
      }
    } finally {
      buffer.dispose();
    }
    return type;
  }

  static void ownPath(String id, String path) {
    if (!path.startsWith('$id/') ||
        !RegExp(r'^[0-9a-f-]{36}/[0-9a-f-]{36}\.(jpg|png|webp)$')
            .hasMatch(path)) {
      throw const FormatException('Invalid private avatar path.');
    }
  }

  static String _uuid() {
    final b = List.generate(16, (_) => Random.secure().nextInt(256));
    b[6] = (b[6] & 15) | 64;
    b[8] = (b[8] & 63) | 128;
    final h = b.map((v) => v.toRadixString(16).padLeft(2, '0')).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
  }

  static Future<bool> save(
    StudentProfile previous,
    String full,
    String display,
    Uint8List? image,
    bool remove,
  ) async {
    validateNames(full, display);
    final id = previous.userId;
    await requireOwner(id);
    String? uploaded, path = remove ? null : previous.avatarPath;
    bool committed = false, cleanupPending = false;
    try {
      if (image != null) {
        final ext = await validateImage(image);
        await requireOwner(id);
        uploaded = '$id/${_uuid()}.$ext';
        await BackendService.client.storage
            .from(profileAvatarBucket)
            .uploadBinary(
              uploaded,
              image,
              fileOptions: FileOptions(
                contentType: ext == 'jpg' ? 'image/jpeg' : 'image/$ext',
                upsert: false,
              ),
            );
        path = uploaded;
      }
      await requireOwner(id);
      final fields = {
        'full_name': full.trim(),
        'display_name': display.trim(),
        'avatar_path': path,
      };
      final row = previous.updatedAt == null
          ? await BackendService.client
                .from('profiles')
                .insert({'user_id': id, ...fields})
                .select()
                .single()
          : await BackendService.client
                .from('profiles')
                .update(fields)
                .eq('user_id', id)
                .eq('updated_at', previous.updatedAt!)
                .select()
                .single();
      committed = true;
      if (BackendService.currentUser?.id == id) {
        state.value = ProfileState(
          profile: StudentProfile.json(row),
          avatar: image ?? (remove ? null : state.value.avatar),
          email: BackendService.currentUser?.email,
        );
      }
      if (previous.avatarPath != null && previous.avatarPath != path) {
        ownPath(id, previous.avatarPath!);
        try {
          await requireOwner(id);
          await BackendService.client.storage.from(profileAvatarBucket).remove([
            previous.avatarPath!,
          ]);
        } catch (_) {
          cleanupPending = true;
        }
      }
      return cleanupPending;
    } finally {
      if (uploaded != null && !committed) {
        try {
          await requireOwner(id);
          await BackendService.client.storage.from(profileAvatarBucket).remove([
            uploaded,
          ]);
        } catch (_) {
          /* Never clean up under a different owner's session. */
        }
      }
    }
  }

  static Future<void> verifyPassword(String owner, String password) async {
    await requireOwner(owner);
    final email = (await BackendService.client.auth.getUser()).user!.email!;
    final response = await BackendService.client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    if (response.user?.id != owner) throw StateError('Your account changed.');
  }
}
