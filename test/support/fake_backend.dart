import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:campus_guide/services/backend_service.dart';

// Isolated HTTP/session simulation, never a hosted Supabase account or JWT.
class FakeBackend {
  static const a = '00000000-0000-0000-0000-000000000001';
  static const b = '00000000-0000-0000-0000-000000000002';
  late final SupabaseClient client;
  int reads = 0, writes = 0;
  int loginRequests = 0, signupRequests = 0;
  bool rejectLogin = false, rejectUser = false;
  bool sessionConfirmed = true, sessionExpired = false;
  bool signupReturnsSession = false;
  Completer<void>? pauseLogin;

  final trace = <String>[];
  Completer<void>? pauseNotesForA;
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
      },
    ],
    b: [
      {
        'id': 'note-b',
        'user_id': b,
        'content_id': 'LOC002',
        'body': 'Test reminder B',
      },
    ],
  };

  FakeBackend() {
    client = SupabaseClient(
      'https://campusguide-test.invalid',
      'public-test-key',
      httpClient: MockClient(_request),
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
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
    http.Response respond(Object body, [int status = 200]) => http.Response(
      jsonEncode(body),
      status,
      request: request,
      headers: {'content-type': 'application/json'},
    );
    if (request.url.path == '/auth/v1/user') {
      return rejectUser
          ? respond({'msg': 'Invalid JWT', 'code': 'bad_jwt'}, 401)
          : respond(client.auth.currentUser!.toJson());
    }
    if (request.url.path == '/auth/v1/signup') {
      signupRequests++;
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
    BackendService.clientForTesting = null;
    await client.dispose();
  }
}
