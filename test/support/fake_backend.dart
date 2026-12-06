import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:campus_guide/services/backend_service.dart';
import 'package:campus_guide/services/profile_service.dart';

// Isolated HTTP/session simulation, never a hosted Supabase account or JWT.
class FakeBackend {
  static const a = '00000000-0000-0000-0000-000000000001';
  static const b = '00000000-0000-0000-0000-000000000002';
  late final SupabaseClient client;
  int reads = 0, writes = 0;
  int noteRevision = 0;
  bool rejectLogout = false, rejectProfileSave = false;
  final avatars = <String, Uint8List>{};
  int logoutRequests = 0;
  final profiles = <String, Map<String, dynamic>>{
    a: {
      'user_id': a,
      'full_name': 'Student A',
      'display_name': 'Alex',
      'avatar_path': null,
      'updated_at': '2026-12-05T00:00:00Z',
    },
    b: {
      'user_id': b,
      'full_name': 'Student B',
      'display_name': 'Bea',
      'avatar_path': null,
      'updated_at': '2026-12-05T00:00:00Z',
    },
  };
  int profileWrites = 0, securityWrites = 0;
  Map<String, dynamic>? lastSecurityUpdate;

  int loginRequests = 0, signupRequests = 0;
  int callbackRequests = 0;
  String? lastSignupRedirect;
  bool signupUsedPkce = false, rejectCallback = false;
  Completer<void>? pauseCallback;
  bool connectionDown = false;
  bool rejectLogin = false, rejectUser = false;
  bool sessionConfirmed = true, sessionExpired = false;
  bool signupReturnsSession = false;
  Completer<void>? pauseLogin;

  final trace = <String>[];
  Completer<void>? pauseNotesForA;
  Completer<void>? pauseNavigation;
  final favorites = <String, Set<String>>{
    a: {'LOC001'},
    b: {'LOC002'},
  };
  final notes = <String, List<Map<String, dynamic>>>{
    a: [
      {
        'id': 'note-a',
        'user_id': a,
        'content_id': 'LOC001',
        'body': 'Test reminder A',
        'updated_at': '2026-12-05T00:00:00Z',
      },
    ],
    b: [
      {
        'id': 'note-b',
        'user_id': b,
        'content_id': 'LOC002',
        'body': 'Test reminder B',
        'updated_at': '2026-12-05T00:00:00Z',
      },
    ],
  };

  FakeBackend({GotrueAsyncStorage? pkceStorage}) {
    client = SupabaseClient(
      'https://campusguide-test.invalid',
      'public-test-key',
      httpClient: MockClient(_request),
      authOptions: AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: pkceStorage == null
            ? AuthFlowType.implicit
            : AuthFlowType.pkce,
        pkceAsyncStorage: pkceStorage,
      ),
    );
    BackendService.clientForTesting = client;
  }

  Future<void> signIn([String owner = a]) => client.auth.setInitialSession(
    jsonEncode({
      'access_token':
          '${_encode({'alg': 'HS256'})}.${_encode({'sub': owner, 'exp': DateTime.now().millisecondsSinceEpoch ~/ 1000 + (sessionExpired ? -60 : 3600)})}.test',
      'refresh_token': 'test',
      'token_type': 'bearer',
      'expires_in': sessionExpired ? -60 : 3600,
      'user': {
        'id': owner,
        'aud': 'authenticated',
        'app_metadata': <String, dynamic>{},
        'user_metadata': <String, dynamic>{},
        'created_at': '2026-12-04T00:00:00Z',
        'email_confirmed_at': sessionConfirmed ? '2026-12-04T00:00:00Z' : null,
        'email': owner == a ? 'a@example.invalid' : 'b@example.invalid',
      },
    }),
  );

  String _encode(Map<String, dynamic> value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  Future<http.Response> _request(http.Request request) async {
    if (connectionDown &&
        ['/auth/v1/token', '/auth/v1/signup'].contains(request.url.path)) {
      throw AuthRetryableFetchException(
        message: 'Synthetic connection unavailable',
      );
    }
    http.Response respond(Object body, [int status = 200]) => http.Response(
      jsonEncode(body),
      status,
      request: request,
      headers: {'content-type': 'application/json'},
    );
    if (request.url.path == '/auth/v1/logout') {
      logoutRequests++;
      return rejectLogout
          ? respond({'msg': 'Temporary failure'}, 500)
          : respond({});
    }
    if (request.url.path == '/auth/v1/user' && request.method == 'PUT') {
      securityWrites++;
      lastSecurityUpdate = jsonDecode(request.body) as Map<String, dynamic>;
      return respond(client.auth.currentUser!.toJson());
    }
    if (request.url.path == '/auth/v1/user') {
      return rejectUser
          ? respond({'msg': 'Invalid JWT', 'code': 'bad_jwt'}, 401)
          : respond(client.auth.currentUser!.toJson());
    }
    if (request.url.path == '/auth/v1/signup') {
      signupRequests++;
      lastSignupRedirect = request.url.queryParameters['redirect_to'];
      final body = jsonDecode(request.body) as Map;
      signupUsedPkce =
          body['code_challenge_method'] == 's256' &&
          body['code_challenge'] != null;
      if (signupReturnsSession) {
        await signIn();
        return respond(client.auth.currentSession!.toJson());
      }
      return respond({
        'user': {
          'id': a,
          'aud': 'authenticated',
          'app_metadata': {},
          'user_metadata': {},
          'created_at': '2026-12-04T00:00:00Z',
        },
      });
    }
    if (request.url.path == '/auth/v1/token') {
      if (request.url.queryParameters['grant_type'] == 'pkce') {
        callbackRequests++;
        if (pauseCallback != null) await pauseCallback!.future;
        if (rejectCallback) {
          return respond({
            'msg': 'Expired confirmation',
            'code': 'flow_state_expired',
          }, 400);
        }
        await signIn();
        return respond(client.auth.currentSession!.toJson());
      }
      loginRequests++;
      if (pauseLogin != null) await pauseLogin!.future;
      if (rejectLogin) {
        return respond({
          'msg': 'Invalid login credentials',
          'code': 'invalid_credentials',
        }, 400);
      }
      sessionExpired = false;
      await signIn();
      return respond(client.auth.currentSession!.toJson());
    }
    if (request.url.path.startsWith('/auth/v1/')) return respond({});
    if (request.url.path.endsWith('/campus_content')) {
      // No hosted traffic or model replacement during app startup widgets.
      return respond([], 400);
    }
    if (request.url.path.contains('/campus_nav_') ||
        request.url.path.endsWith('/campus_location_navigation')) {
      if (pauseNavigation != null) await pauseNavigation!.future;
      return respond({
        'code': 'PGRST205',
        'message': 'Isolated missing relation',
      }, 404);
    }

    final token =
        request.headers['Authorization'] ??
        request.headers['authorization'] ??
        '';
    String? owner;
    try {
      owner = (jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(token.split('.')[1]))),
      ) as Map)['sub'];
    } catch (_) {
      /* Deliberately missing session. */
    }
    if (owner == null) {
      return respond({'message': 'Sign in required', 'code': '42501'}, 401);
    }
    final query = request.url.queryParameters;
    if (query['user_id'] != null && query['user_id'] != 'eq.$owner') {
      return respond({'message': 'Owner mismatch', 'code': '42501'}, 403);
    }
    final table = request.url.path.split('/').last;
    if (request.url.path.startsWith('/storage/v1/object/')) {
      final rest = request.url.path
          .substring('/storage/v1/object/'.length)
          .replaceFirst(RegExp(r'^authenticated/'), '');
      final file = Uri.decodeComponent(
        rest.substring('campus-profile-avatars/'.length.clamp(0, rest.length)),
      );
      if (request.method == 'DELETE') {
        final data = jsonDecode(request.body) as Map;
        final paths = List<String>.from(data['prefixes']);
        if (paths.any((p) => !p.startsWith('$owner/'))) {
          return respond({'message': 'Owner mismatch'}, 403);
        }
        for (final p in paths) {
          avatars.remove(p);
        }
        return respond([
          for (final p in paths) {'name': p},
        ]);
      }
      if (!file.startsWith('$owner/')) {
        return respond({'message': 'Owner mismatch'}, 403);
      }
      if (request.method == 'POST') {
        var bytes = request.bodyBytes;
        final boundary = request.headers['content-type']
            ?.split('boundary=')
            .last;
        if (request.headers['content-type']?.contains('multipart') == true &&
            boundary != null) {
          final text = latin1.decode(bytes),
              start = text.toLowerCase().indexOf('content-type: image/'),
              offset = text.indexOf('\r\n\r\n', start) + 4,
              end = text.indexOf('\r\n--$boundary', offset);
          bytes = Uint8List.fromList(bytes.sublist(offset, end));
        }
        avatars[file] = bytes;
        return respond({'Key': 'campus-profile-avatars/$file'});
      }
      if (request.method == 'GET') {
        final bytes = avatars[file];
        return bytes == null
            ? respond({'message': 'Missing'}, 404)
            : http.Response.bytes(
                bytes,
                200,
                headers: {'content-type': 'image/png'},
              );
      }
    }
    if (table == 'profiles') {
      if (request.method == 'GET') {
        return respond(
          request.headers.entries.any(
                (e) =>
                    e.key.toLowerCase() == 'accept' &&
                    e.value.contains('vnd.pgrst.object'),
              )
              ? profiles[owner]!
              : [profiles[owner]],
        );
      }
      if (rejectProfileSave) {
        return respond({
          'message': 'Synthetic save failure',
          'code': 'XX000',
        }, 500);
      }
      final data = jsonDecode(request.body) as Map<String, dynamic>;
      if (data['user_id'] != null && data['user_id'] != owner) {
        return respond({'code': '42501', 'message': 'Owner mismatch'}, 403);
      }
      if (query['updated_at'] != null &&
          query['updated_at'] != 'eq.${profiles[owner]!['updated_at']}') {
        return respond({'code': 'PGRST116', 'message': 'Conflict'}, 406);
      }
      profileWrites++;
      profiles[owner] = {
        ...profiles[owner]!,
        ...data,
        'updated_at':
            '2026-12-05T00:00:${profileWrites.toString().padLeft(2, '0')}Z',
      };
      return respond(
        request.headers.entries.any(
              (e) =>
                  e.key.toLowerCase() == 'accept' &&
                  e.value.contains('vnd.pgrst.object'),
            )
            ? profiles[owner]!
            : [profiles[owner]],
      );
    }

    trace.add(
      '${request.method} $table owner=${owner == a ? "A" : "B"} kind=${query['campus_content.kind']}',
    );
    if (request.method == 'GET') {
      reads++;
      if (table == 'favorites') {
        final kind = query['campus_content.kind'];
        return respond([
          for (final id in favorites[owner] ?? <String>{})
            if (kind == null ||
                kind == (id.startsWith('LOC') ? 'eq.location' : 'eq.procedure'))
              {
                'content_id': id,
                'campus_content': {
                  'kind': id.startsWith('LOC') ? 'location' : 'procedure',
                },
              },
        ]);
      }
      if (table == 'personal_notes') {
        final snapshot = [
          for (final note in notes[owner] ?? <Map<String, dynamic>>[])
            {...note},
        ];
        if (owner == a && pauseNotesForA != null) await pauseNotesForA!.future;
        return respond(snapshot);
      }
    }
    writes++;
    if (table == 'personal_notes') {
      final owned = notes.putIfAbsent(owner, () => []);
      final id = query['id']?.replaceFirst('eq.', '');
      final found = owned.where((note) => note['id'] == id).firstOrNull;
      if (request.method == 'DELETE') {
        if (found == null) return respond({'code': 'PGRST116'}, 406);
        owned.remove(found);
        return respond({'id': id});
      }
      final body = jsonDecode(request.body) as Map;
      final contentId = body['content_id'] ?? found?['content_id'];
      if ((request.method == 'POST' && body['user_id'] != owner) ||
          !(favorites[owner]?.contains(contentId) ?? false) ||
          body['body'] is! String ||
          (body['body'] as String).trim().isEmpty ||
          (body['body'] as String).length > 2000) {
        return respond({'code': '42501'}, 403);
      }
      final updated = DateTime.utc(
        2026,
        12,
        5,
        0,
        1,
        ++noteRevision,
      ).toIso8601String();
      if (request.method == 'POST') {
        owned.add({
          'id': 'added-$noteRevision',
          'user_id': owner,
          'content_id': contentId,
          'body': body['body'],
          'updated_at': updated,
        });
        return respond([]);
      }
      if (request.method == 'PATCH' &&
          found != null &&
          query['content_id'] == 'eq.$contentId') {
        found['body'] = body['body'];
        found['updated_at'] = updated;
        return respond({'id': id});
      }
      return respond({'code': 'PGRST116'}, 406);
    }
    if (table == 'favorites' && request.method == 'DELETE') {
      final id = query['content_id']?.replaceFirst('eq.', '');
      favorites[owner]?.remove(id);
      notes[owner]?.removeWhere((note) => note['content_id'] == id);
      return respond([]);
    }
    if (table == 'favorites' && request.method == 'POST') {
      final body = jsonDecode(request.body) as Map;
      if (body['user_id'] != owner) {
        return respond({'message': 'Owner mismatch', 'code': '42501'}, 403);
      }
      final added = favorites
          .putIfAbsent(owner, () => {})
          .add(body['content_id']);
      return added
          ? respond([])
          : respond({'message': 'Duplicate', 'code': '23505'}, 409);
    }
    return respond({
      'message': 'Unexpected mock request',
      'code': 'MOCK_UNHANDLED',
    }, 500);
  }

  Future<void> dispose() async {
    await BackendService.authCallbacks.resetForTesting();
    ProfileService.clear();
    BackendService.logoutNotice.value = null;
    BackendService.clientForTesting = null;
    await client.dispose();
  }
}
