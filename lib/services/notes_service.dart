import 'backend_service.dart';

class PersonalNote {
  final String id;
  final String contentId;
  final String body;
  final DateTime? updatedAt;
  const PersonalNote({
    required this.id,
    required this.contentId,
    required this.body,
    this.updatedAt,
  });
  factory PersonalNote.fromJson(Map<String, dynamic> json) => PersonalNote(
    id: json['id'] as String,
    contentId: json['content_id'] as String,
    body: json['body'] as String,
    updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? ''),
  );
}

class NotesService {
  static Future<List<PersonalNote>> read() async {
    final user = BackendService.requireUser();
    final data = await BackendService.client
        .from('personal_notes')
        .select('id,content_id,body,updated_at')
        .eq('user_id', user)
        .order('created_at');
    return data.map(PersonalNote.fromJson).toList();
  }

  static Future<void> save(String contentId, String body, {String? id}) async {
    final user = BackendService.requireUser();
    body = body.trim();
    if (body.isEmpty || body.length > 2000) {
      throw ArgumentError('Enter a note of 1 to 2000 characters.');
    }
    if (id == null) {
      await BackendService.client.from('personal_notes').insert({
        'user_id': user,
        'content_id': contentId,
        'body': body,
      });
    } else {
      await BackendService.client
          .from('personal_notes')
          .update({'body': body})
          .eq('user_id', user)
          .eq('id', id)
          .eq('content_id', contentId)
          .select('id')
          .single();
    }
  }

  static Future<void> delete(String id) async {
    final user = BackendService.requireUser();
    await BackendService.client
        .from('personal_notes')
        .delete()
        .eq('user_id', user)
        .eq('id', id)
        .select('id')
        .single();
  }
}
