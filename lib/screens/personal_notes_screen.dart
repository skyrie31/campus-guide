import '../widgets/authenticated_content.dart';
import '../widgets/campus_ui.dart';
import '../theme/app_colors.dart';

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
                  const SizedBox(height: 20),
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
        note == null ? 'Note added.' : 'Note updated.',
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
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(success)));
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
          content: const Text(
            'This note will be permanently removed. Your saved campus item will stay in Favorites.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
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

  String _updatedLabel(DateTime? updatedAt) {
    if (updatedAt == null) return 'Updated time unavailable';
    final value = updatedAt.toUtc();
    final localizations = MaterialLocalizations.of(context);
    return 'Updated ${localizations.formatShortDate(value)} · ${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(value))} UTC';
  }

  @override
  Widget build(BuildContext context) => AuthenticatedContent(
    builder: (context) => Scaffold(
      appBar: AppBar(
        title: const Text('Personal notes'),
        actions: [
          IconButton(
            tooltip: 'Refresh saved records',
            onPressed: _busy || _loading ? null : _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: CampusPage(
          maxWidth: 840,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageIntro(
                eyebrow: 'Private to your account',
                title: 'A place to remember.',
                description:
                    'Keep a reminder alongside a saved place or procedure.',
                action: _saved.isEmpty
                    ? null
                    : FilledButton.icon(
                        onPressed: _busy ? null : _edit,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add note'),
                      ),
              ),
              if (_loading)
                const CampusLoading(label: 'Loading personal notes...')
              else if (_error != null)
                CampusStateView(
                  icon: Icons.cloud_off_outlined,
                  title: 'Unable to load notes',
                  message: _error!,
                  error: true,
                  onAction: _load,
                )
              else if (_notes.isEmpty)
                CampusStateView(
                  icon: Icons.edit_note_outlined,
                  title: 'Room for a reminder',
                  message: _saved.isEmpty
                      ? 'Save a campus location or procedure first, then add your own notes.'
                      : 'No notes yet. Add a reminder to one of your saved items.',
                )
              else ...[
                const SizedBox(height: 24),
                for (final note in _notes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: CampusSurface(
                      color: const Color(0xFFFAF7EB),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.menu_book_outlined,
                                size: 18,
                                color: AppColors.warning,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Personal Note',
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(color: AppColors.warning),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.bookmark_outline_rounded,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _saved[note.contentId] ?? note.contentId,
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(color: AppColors.primary),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            note.body,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(height: 1.65),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _updatedLabel(note.updatedAt),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.textMuted),
                          ),
                          const Padding(
                            padding: EdgeInsets.only(top: 16, bottom: 4),
                            child: Divider(),
                          ),
                          Wrap(
                            spacing: 8,
                            children: [
                              TextButton.icon(
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(48, 48),
                                ),
                                onPressed: _busy
                                    ? null
                                    : () => _edit(note: note),
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                label: const Text('Edit'),
                              ),
                              TextButton.icon(
                                onPressed: _busy ? null : () => _delete(note),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.error,
                                  minimumSize: const Size(48, 48),
                                ),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                ),
                                label: const Text('Delete'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
