import '../widgets/authenticated_content.dart';
import '../widgets/responsive_content.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import '../services/backend_service.dart';
import '../services/favorites_service.dart';
import '../services/notes_service.dart';
import '../services/sample_data_service.dart';

class PersonalNotesScreen extends StatefulWidget {
  const PersonalNotesScreen({super.key});
  @override
  State<PersonalNotesScreen> createState() => _PersonalNotesScreenState();
}

class _PersonalNotesScreenState extends State<PersonalNotesScreen>
    with WidgetsBindingObserver {
  List<PersonalNote> _notes = [];
  Map<String, String> _saved = {};
  bool _loading = true, _busy = false;
  String? _error;
  StreamSubscription<dynamic>? _authSubscription;
  int _loadVersion = 0;
  String? _owner;
  BuildContext? _personalDialogContext;
  TextEditingController? _activeEditor;
  bool get _signedIn => BackendService.signedIn;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _owner = BackendService.currentUser?.id;
    if (BackendService.ready) {
      _authSubscription = BackendService.client.auth.onAuthStateChange.listen(
        (_) {
          if (!mounted) return;
          final owner = BackendService.currentUser?.id;
          if (owner == _owner) return;
          _owner = owner;
          _activeEditor?.clear();
          final dialog = _personalDialogContext;
          _personalDialogContext = null;
          if (dialog != null &&
              dialog.mounted &&
              (ModalRoute.of(dialog)?.isCurrent ?? false)) {
            Navigator.of(dialog).pop();
          }
          setState(() {
            _notes = [];
            _saved = {};
            _busy = false;
            _loading = true;
          });
          _load();
        },
        onError: (Object _) {
          if (!mounted) return;
          _loadVersion++;
          setState(() {
            _notes = [];
            _saved = {};
            _loading = false;
            _error = 'Your account could not be refreshed. Check your connection and retry.';
          });
        },
      );
    }
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_busy) _load();
  }

  Future<void> _load() async {
    final version = ++_loadVersion;
    if (!_signedIn) {
      if (mounted) {
        setState(() {
          _notes = [];
          _saved = {};
          _error = null;
          _loading = false;
        });
      }
      return;
    }
    final owner = BackendService.client.auth.currentUser?.id;
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final notes = await NotesService.read();
      final ids = {
        ...await FavoritesService.getLocationFavorites(),
        ...await FavoritesService.getProcedureFavorites(),
      };
      if (!mounted ||
          version != _loadVersion ||
          BackendService.currentUser?.id != owner) {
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
      if (mounted &&
          version == _loadVersion &&
          BackendService.currentUser?.id == owner) {
        setState(() {
          _error = 'Your notes could not be loaded. Please try again.';
          _loading = false;
        });
      }
    }
  }

  Future<void> _edit({PersonalNote? note}) async {
    final owner = BackendService.currentUser?.id;
    if (_saved.isEmpty || _busy) return;
    final controller = TextEditingController(text: note?.body ?? '');
    _activeEditor = controller;
    var contentId = note?.contentId ?? _saved.keys.first;
    final form = GlobalKey<FormState>();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) {
        _personalDialogContext = context;
        return AlertDialog(
          scrollable: true,
          title: Text(
            note == null ? 'Add personal note' : 'Edit personal note',
          ),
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
                            child: Text(
                              x.value,
                              overflow: TextOverflow.ellipsis,
                            ),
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
                    decoration: const InputDecoration(
                      labelText: 'Personal note',
                    ),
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
        );
      },
    );
    _personalDialogContext = null;
    if (identical(_activeEditor, controller)) _activeEditor = null;
    final body = controller.text;
    // Dispose after the dialog route's closing animation releases its text field.
    Future<void>.delayed(const Duration(seconds: 1), controller.dispose);
    if (accepted == true &&
        mounted &&
        owner != null &&
        owner == BackendService.currentUser?.id) {
      await _change(
        () => NotesService.save(contentId, body, id: note?.id),
        'Note saved.',
      );
    }
  }

  Future<void> _change(Future<void> Function() action, String success) async {
    if (_busy) return;
    final owner = BackendService.currentUser?.id;
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted || owner != BackendService.currentUser?.id) return;
      await _load();
      if (mounted && owner == BackendService.currentUser?.id) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(success)));
      }
    } catch (_) {
      if (mounted && owner == BackendService.currentUser?.id) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Change could not be saved. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted && owner == BackendService.currentUser?.id) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _delete(PersonalNote note) async {
    final owner = BackendService.currentUser?.id;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) {
        _personalDialogContext = context;
        return AlertDialog(
          scrollable: true,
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
        );
      },
    );
    _personalDialogContext = null;
    if (yes == true &&
        owner != null &&
        owner == BackendService.currentUser?.id) {
      await _change(() => NotesService.delete(note.id), 'Note deleted.');
    }
  }

  @override
  Widget build(BuildContext context) =>
      AuthenticatedContent(builder: _buildContent);

  Widget _buildContent(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Personal notes'),
      actions: [
        if (_signedIn)
          IconButton(
            tooltip: 'Refresh saved records',
            onPressed: _busy || _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
      ],
    ),
    floatingActionButton: _signedIn && _saved.isNotEmpty
        ? FloatingActionButton.extended(
            onPressed: _busy ? null : _edit,
            label: const Text('Add note'),
            icon: const Icon(Icons.add),
          )
        : null,
    body: _loading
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
            child: ResponsiveContent(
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
          ),
  );
}
