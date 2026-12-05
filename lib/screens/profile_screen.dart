import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/backend_service.dart';
import '../services/profile_service.dart';
import '../widgets/account_aware_state.dart';
import '../widgets/authenticated_content.dart';
import '../widgets/campus_ui.dart';
import '../widgets/profile_identity.dart';
import '../theme/app_colors.dart';
import 'favorites_screen.dart';
import 'personal_notes_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with WidgetsBindingObserver, AccountAwareState<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _full = TextEditingController(),
      _display = TextEditingController(),
      _current = TextEditingController(),
      _password = TextEditingController(),
      _confirm = TextEditingController(),
      _email = TextEditingController(),
      _nonce = TextEditingController();
  final _hidden = <String, bool>{};
  String? _mode, _message;
  StudentProfile? _base;
  Uint8List? _image;
  bool _dirty = false, _busy = false, _failed = false, _remove = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ProfileService.bind();
    unawaited(Future.microtask(ProfileService.refresh));
  }

  @override
  void dispose() {
    if (_image != null) {
      PaintingBinding.instance.imageCache.evict(MemoryImage(_image!));
    }
    WidgetsBinding.instance.removeObserver(this);
    for (final c in [
      _full,
      _display,
      _current,
      _password,
      _confirm,
      _email,
      _nonce,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_busy) {
      unawaited(ProfileService.refresh());
    }
  }

  @override
  void accountChanged() {
    for (final c in [
      _full,
      _display,
      _current,
      _password,
      _confirm,
      _email,
      _nonce,
    ]) {
      c.clear();
    }
    if (mounted) {
      setState(() {
        _mode = null;
        _base = null;
        _dropImage();
        _dirty = false;
        _message = null;
        _busy = false;
      });
    }
  }

  void _dropImage() {
    if (_image != null) {
      PaintingBinding.instance.imageCache.evict(MemoryImage(_image!));
    }
    _image = null;
  }

  void _edit(String mode) {
    setState(() {
      _mode = mode;
      _base = ProfileService.state.value.profile;
      _full.text = _base?.fullName ?? '';
      _display.text = _base?.displayName ?? '';
      _current.clear();
      _password.clear();
      _confirm.clear();
      _email.clear();
      _nonce.clear();
      _dirty = false;
      _dropImage();
      _remove = false;
      _message = null;
      _hidden.clear();
    });
  }

  Future<bool> _ask(String title, String message, String action) =>
      showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(child: Text(message)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(action),
            ),
          ],
        ),
      ).then((v) => v ?? false);
  Future<void> _cancel() async {
    if (_busy) return;
    if (_dirty &&
        !await _ask(
          'Discard unsaved changes?',
          'Your unsaved account changes will be discarded.',
          'Discard changes',
        )) {
      return;
    }
    if (mounted) {
      setState(() {
        _mode = null;
        _dirty = false;
        _dropImage();
        _base = null;
        _message = null;
        _current.clear();
        _password.clear();
        _confirm.clear();
        _nonce.clear();
      });
    }
  }

  Future<void> _back() async {
    await _cancel();
    if (mounted && _mode == null) {
      await Future<void>.delayed(Duration.zero);
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _run(Future<String> Function(String id) operation) async {
    if (_busy || !BackendService.signedIn) return;
    final id = BackendService.requireUser();
    setState(() {
      _busy = true;
      _message = null;
      _failed = false;
    });
    try {
      final result = await operation(id);
      if (!mounted || BackendService.currentUser?.id != id) return;
      setState(() {
        _mode = null;
        _dirty = false;
        _dropImage();
        _base = null;
        _message = result;
        _current.clear();
        _password.clear();
        _confirm.clear();
        _nonce.clear();
      });
      await ProfileService.refresh();
    } catch (e) {
      if (mounted && BackendService.currentUser?.id == id) {
        setState(() {
          _failed = true;
          _message = e is FormatException
              ? e.message
              : e is AuthException
              ? e.message
              : e is StateError
              ? e.message
              : 'Your change could not be saved. Refresh your account and retry. It may have changed on another device.';
        });
      }
    } finally {
      if (mounted && BackendService.currentUser?.id == id) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    FocusManager.instance.primaryFocus?.unfocus();
    await _run((id) async {
      if (_mode == 'profile') {
        if (_base == null) {
          throw StateError('Refresh your profile before saving.');
        }
        final pending = await ProfileService.save(
          _base!,
          _full.text,
          _display.text,
          _image,
          _remove,
        );
        return pending
            ? 'Profile saved. An old private image could not be removed. Contact the CampusGuide team for cleanup.'
            : 'Profile changes saved.';
      }
      await ProfileService.verifyPassword(id, _current.text);
      await ProfileService.requireOwner(id);
      if (_mode == 'password') {
        await BackendService.client.auth.updateUser(
          UserAttributes(
            password: _password.text,
            currentPassword: _current.text,
            nonce: _nonce.text.trim().isEmpty ? null : _nonce.text.trim(),
          ),
        );
        return 'Password changed securely.';
      }
      await BackendService.client.auth.updateUser(
        UserAttributes(email: _email.text.trim()),
      );
      return 'Check the confirmation emails at your current and new addresses. Your email changes only after the required verification.';
    });
  }

  Future<void> _pick() async {
    if (_busy) return;
    final id = BackendService.requireUser();
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file == null) return;
      if (await file.length() > maxAvatarBytes) {
        throw const FormatException('Choose an image no larger than 2 MB.');
      }
      final bytes = await file.readAsBytes();
      await ProfileService.validateImage(bytes);
      if (mounted && BackendService.currentUser?.id == id) {
        setState(() {
          _dropImage();
          _image = bytes;
          _remove = false;
          _dirty = true;
          _message = null;
        });
      }
    } catch (e) {
      if (mounted && BackendService.currentUser?.id == id) {
        setState(() {
          _failed = true;
          _message = e is FormatException ? e.message : 'The image could not be opened. Choose a valid JPEG, PNG or WebP image.';
        });
      }
    }
  }

  Future<void> _logout() async {
    final owner = BackendService.requireUser();
    if (_busy || !await _ask(logoutTitle, logoutMessage, 'Log out')) return;
    if (!mounted) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await ProfileService.requireOwner(owner);
      await BackendService.logout();
      ProfileService.clear();
    } catch (_) {
      if (mounted) {
        setState(() {
          _failed = true;
          _message = 'Unable to log out. Check your connection and try again.';
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _text(
    String label,
    TextEditingController controller, {
    bool required = false,
    bool email = false,
  }) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: TextFormField(
      controller: controller,
      enabled: !_busy,
      maxLength: email ? 254 : 100,
      keyboardType: email ? TextInputType.emailAddress : TextInputType.text,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(labelText: label, counterText: ''),
      onChanged: (_) => setState(() => _dirty = true),
      validator: (v) {
        if (required && (v?.trim().isEmpty ?? true)) return 'Enter $label.';
        if (email &&
            !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v?.trim() ?? '')) {
          return 'Enter a valid email address.';
        }
        return null;
      },
    ),
  );
  Widget _secret(
    String label,
    TextEditingController controller, {
    bool newPassword = false,
    bool confirm = false,
  }) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: TextFormField(
      controller: controller,
      enabled: !_busy,
      obscureText: _hidden[label] ?? true,
      autofillHints: [
        newPassword ? AutofillHints.newPassword : AutofillHints.password,
      ],
      maxLength: 128,
      decoration: InputDecoration(
        labelText: label,
        counterText: '',
        suffixIcon: IconButton(
          tooltip: (_hidden[label] ?? true)
              ? 'Show ${label.toLowerCase()}'
              : 'Hide ${label.toLowerCase()}',
          onPressed: _busy
              ? null
              : () =>
                    setState(() => _hidden[label] = !(_hidden[label] ?? true)),
          icon: Icon(
            (_hidden[label] ?? true)
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
        ),
      ),
      onChanged: (_) => setState(() => _dirty = true),
      validator: (v) {
        if (v?.isEmpty ?? true) return 'Enter $label.';
        if (newPassword && v!.length < 8) return 'Use at least 8 characters.';
        if (confirm && v != _password.text) return 'Passwords do not match.';
        return null;
      },
    ),
  );
  Widget _section(String title, List<Widget> children) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: CampusSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => AuthenticatedContent(
    builder: (context) => PopScope(
      canPop: !_dirty && !_busy,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_busy) unawaited(_back());
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Your account'),
          actions: [
            IconButton(
              tooltip: 'Refresh account',
              onPressed: _busy || _mode != null ? null : ProfileService.refresh,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: ValueListenableBuilder<ProfileState>(
          valueListenable: ProfileService.state,
          builder: (context, state, _) => CampusPage(
            maxWidth: 800,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CampusSurface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const ProfileIdentity(showName: false),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  state.email ??
                                      BackendService.currentUser?.email ??
                                      '',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Email verified · Private student account',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      OutlinedButton(
                        onPressed:
                            _busy || state.profile == null || _mode != null
                            ? null
                            : () => _edit('profile'),
                        child: const Text('Edit Profile'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (state.loading) ...[
                  const LinearProgressIndicator(),
                  const SizedBox(height: 16),
                ],
                if (state.error != null) ...[
                  CampusNotice(state.error!),
                  const SizedBox(height: 16),
                ],
                if (_message != null) ...[
                  CampusNotice(_message!, error: _failed),
                  const SizedBox(height: 16),
                ],
                if (_mode != null)
                  _section(
                    _mode == 'profile'
                        ? 'Edit Profile'
                        : _mode == 'password'
                        ? 'Change password'
                        : 'Update email address',
                    [
                      Form(
                        key: _form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_mode == 'profile') ...[
                              if (_image != null)
                                Center(
                                  child: CircleAvatar(
                                    radius: 40,
                                    backgroundImage: MemoryImage(_image!),
                                  ),
                                )
                              else if (_remove)
                                Center(
                                  child: CircleAvatar(
                                    radius: 40,
                                    child: Text(state.initials),
                                  ),
                                )
                              else
                                const Center(
                                  child: ProfileIdentity(showName: false),
                                ),
                              TextButton.icon(
                                onPressed: _busy ? null : _pick,
                                icon: const Icon(Icons.photo_outlined),
                                label: const Text('Change profile picture'),
                              ),
                              const Text(
                                'JPEG, PNG or WebP · Up to 2 MB and 4096 × 4096 pixels',
                                textAlign: TextAlign.center,
                              ),
                              if (_image != null || _base?.avatarPath != null)
                                TextButton(
                                  onPressed: _busy
                                      ? null
                                      : () => setState(() {
                                          _dropImage();
                                          _remove = true;
                                          _dirty = true;
                                        }),
                                  child: const Text('Remove profile picture'),
                                ),
                              _text('Full name', _full, required: true),
                              _text('Preferred display name', _display),
                            ] else ...[
                              _secret('Current password', _current),
                              if (_mode == 'password') ...[
                                _secret(
                                  'New password',
                                  _password,
                                  newPassword: true,
                                ),
                                _secret(
                                  'Confirm new password',
                                  _confirm,
                                  newPassword: true,
                                  confirm: true,
                                ),
                                _text(
                                  'Verification code (if requested)',
                                  _nonce,
                                ),
                                TextButton(
                                  onPressed: _busy
                                      ? null
                                      : () async {
                                          setState(() => _busy = true);
                                          try {
                                            await BackendService.client.auth
                                                .reauthenticate();
                                            if (mounted) {
                                              setState(() {
                                                _failed = false;
                                                _message = 'Check your email for the password verification code.';
                                              });
                                            }
                                          } catch (_) {
                                            if (mounted) {
                                              setState(() {
                                                _failed = true;
                                                _message = 'The code could not be sent. Please retry.';
                                              });
                                            }
                                          } finally {
                                            if (mounted) {
                                              setState(() => _busy = false);
                                            }
                                          }
                                        },
                                  child: const Text(
                                    'Request verification code',
                                  ),
                                ),
                              ] else ...[
                                _text(
                                  'New email address',
                                  _email,
                                  required: true,
                                  email: true,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Keep your current address until the Supabase verification flow is complete.',
                                ),
                              ],
                            ],
                            const SizedBox(height: 24),
                            FilledButton(
                              onPressed: _busy ? null : _save,
                              child: _busy
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('Save Changes'),
                            ),
                            TextButton(
                              onPressed: _busy ? null : _cancel,
                              child: const Text('Cancel'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                else ...[
                  _section('Personal Information', [
                    Text(
                      'Full name',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    Text(
                      state.profile?.fullName.isNotEmpty == true
                          ? state.profile!.fullName
                          : 'Not added',
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Preferred display name',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    Text(
                      state.profile?.displayName.isNotEmpty == true
                          ? state.profile!.displayName
                          : 'Not added',
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Email address',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    Text(
                      state.email ?? BackendService.currentUser?.email ?? '',
                    ),
                  ]),
                  _section('Account Security', [
                    const Text(
                      'Your profile and pictures are private. Refresh this page to see changes made on another device.',
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: _busy ? null : () => _edit('password'),
                      child: const Text('Change password'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: _busy ? null : () => _edit('email'),
                      child: const Text('Update email address'),
                    ),
                  ]),
                  _section('Your saved information', [
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const FavoritesScreen(),
                        ),
                      ),
                      child: const Text('Favorites'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const PersonalNotesScreen(),
                        ),
                      ),
                      child: const Text('Personal notes'),
                    ),
                  ]),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _logout,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                    ),
                    icon: const Icon(Icons.logout_rounded),
                    label: Text(_busy ? 'Signing out…' : 'Log out'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
