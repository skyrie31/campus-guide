import 'dart:async';

import 'package:flutter/material.dart';

import '../services/backend_service.dart';
import '../services/favorites_service.dart';
import '../services/notes_service.dart';
import '../services/sample_data_service.dart';
import 'account_screen.dart';

class PersonalNotesScreen extends StatefulWidget {
  const PersonalNotesScreen({super.key});
  @override
  State<PersonalNotesScreen> createState() => _PersonalNotesScreenState();
}

class _PersonalNotesScreenState extends State<PersonalNotesScreen> {
  List<PersonalNote> _notes = [];
  Map<String, String> _saved = {};
  bool _loading = true, _busy = false;
  String? _error;
  StreamSubscription<dynamic>? _authSubscription;
  bool get _signedIn =>
      BackendService.configured &&
      BackendService.client.auth.currentUser != null;
  @override
  void initState() {
    super.initState();
    if (BackendService.configured) {
      _authSubscription = BackendService.client.auth.onAuthStateChange.listen((
        _,
      ) {
        if (!mounted) return;
        setState(() {
          _notes = [];
          _saved = {};
          _loading = true;
        });
        _load();
      });
    }
    _load();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    if (!_signedIn) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    final owner = BackendService.client.auth.currentUser?.id;
    try {
      final notes = await NotesService.read();
      final ids = {
        ...await FavoritesService.getLocationFavorites(),
        ...await FavoritesService.getProcedureFavorites(),
      };
      if (!mounted || BackendService.client.auth.currentUser?.id != owner) {
        return;
      }
      setState(() {
        _notes = notes;
        _error = null;
        _loading = false;
        _saved = {
          for (final x in SampleDataService.locations.where(
            (x) => ids.contains(x.id),
          ))
            x.id: x.name,
          for (final x in SampleDataService.procedures.where(
            (x) => ids.contains(x.id),
          ))
            x.id: x.title,
        };
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Your notes could not be loaded. Please try again.';
          _loading = false;
        });
      }
    }
  }

  Future<void> _edit({PersonalNote? note}) async {
    if (_saved.isEmpty || _busy) return;
    final controller = TextEditingController(text: note?.body ?? '');
    var contentId = note?.contentId ?? _saved.keys.first;
    final form = GlobalKey<FormState>();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(note == null ? 'Add personal note' : 'Edit personal note'),
        content: SingleChildScrollView(
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: contentId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Saved item'),
                  items: _saved.entries
                      .map(
                        (x) => DropdownMenuItem(
                          value: x.key,
                          child: Text(x.value, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: note == null ? (v) => contentId = v! : null,
                ),
                TextFormField(
                  controller: controller,
                  maxLength: 2000,
                  minLines: 3,
                  maxLines: 8,
                  decoration: const InputDecoration(labelText: 'Personal note'),
                  validator: (v) =>
                      (v?.trim().isEmpty ?? true) ? 'Enter a note.' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) Navigator.pop(context, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    final body = controller.text;
    // Dispose after the dialog route's closing animation releases its text field.
    Future<void>.delayed(const Duration(seconds: 1), controller.dispose);
    if (accepted == true && mounted) {
      await _change(
        () => NotesService.save(contentId, body, id: note?.id),
        'Note saved.',
      );
    }
  }

  Future<void> _change(Future<void> Function() action, String success) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(success)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Change could not be saved. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(PersonalNote note) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this note?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true) {
      await _change(() => NotesService.delete(note.id), 'Note deleted.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Personal notes')),
    floatingActionButton: _signedIn && _saved.isNotEmpty
        ? FloatingActionButton.extended(
            onPressed: _busy ? null : _edit,
            label: const Text('Add note'),
            icon: const Icon(Icons.add),
          )
        : null,
    body: !_signedIn
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Sign in to access personal notes shared with your web account.',
                  ),
                  TextButton(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const AccountScreen(),
                        ),
                      );
                      if (mounted) {
                        setState(() => _loading = true);
                        _load();
                      }
                    },
                    child: const Text('Student account'),
                  ),
                ],
              ),
            ),
          )
        : _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_error!),
                TextButton(onPressed: _load, child: const Text('Retry')),
              ],
            ),
          )
        : RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (_notes.isEmpty)
                  Text(
                    _saved.isEmpty
                        ? 'Save a campus location or procedure first, then add your own notes.'
                        : 'No notes yet. Add a reminder to one of your saved items.',
                  ),
                for (final note in _notes)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _saved[note.contentId] ?? note.contentId,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(note.body),
                          Wrap(
                            children: [
                              TextButton(
                                onPressed: _busy
                                    ? null
                                    : () => _edit(note: note),
                                child: const Text('Edit'),
                              ),
                              TextButton(
                                onPressed: _busy ? null : () => _delete(note),
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
  );
}
