import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/backend_service.dart';
import '../widgets/campus_ui.dart';
import '../theme/app_colors.dart';
import 'favorites_screen.dart';
import 'personal_notes_screen.dart';

/// Existing account entry point remains compatible with all current links.
class AccountScreen extends StatelessWidget {
  final bool createAccount;
  const AccountScreen({super.key, this.createAccount = false});
  @override
  Widget build(BuildContext context) => BackendService.signedIn
      ? const _SignedInAccount()
      : createAccount
      ? const RegisterScreen()
      : const LoginScreen();
}

class LoginScreen extends StatelessWidget {
  final String? message;
  final VoidCallback? onRetry;
  const LoginScreen({super.key, this.message, this.onRetry});
  @override
  Widget build(BuildContext context) => _AuthenticationForm(
    key: const ValueKey('login'),
    register: false,
    message: message,
    onRetry: onRetry,
  );
}

class RegisterScreen extends StatelessWidget {
  final bool loginBelow;
  const RegisterScreen({super.key, this.loginBelow = false});
  @override
  Widget build(BuildContext context) => _AuthenticationForm(
    key: const ValueKey('register'),
    register: true,
    loginBelow: loginBelow,
  );
}

class _AuthenticationForm extends StatefulWidget {
  final bool register;
  final bool loginBelow;
  final String? message;
  final VoidCallback? onRetry;
  const _AuthenticationForm({
    super.key,
    required this.register,
    this.loginBelow = false,
    this.message,
    this.onRetry,
  });
  @override
  State<_AuthenticationForm> createState() => _AuthenticationFormState();
}

class _AuthenticationFormState extends State<_AuthenticationForm> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false,
      _hidePassword = true,
      _hideConfirm = true,
      _success = false;
  bool _connectionFailed = false;
  String? _message;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _switchPage() {
    if (_busy) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (widget.register) {
      if (widget.loginBelow) {
        Navigator.of(context).pop();
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        );
      }
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const RegisterScreen(loginBelow: true),
        ),
      );
    }
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (!BackendService.ready) return;
    setState(() {
      _busy = true;
      _message = null;
      _success = false;
      _connectionFailed = false;
    });
    try {
      final auth = BackendService.client.auth;
      if (widget.register) {
        await BackendService.register(_email.text.trim(), _password.text);
        if (mounted) {
          setState(() {
            _success = true;
            _message =
                'Check your email to confirm your account, then sign in.';
            _password.clear();
            _confirm.clear();
          });
        }
      } else {
        await auth.signInWithPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
        if (!BackendService.signedIn) {
          await auth.signOut(scope: SignOutScope.local);
          throw const AuthException('Confirm your email, then sign in.');
        }
        // The central Auth listener replaces the entire route stack.
      }
    } on AuthException catch (error) {
      if (mounted) {
        setState(() {
          _connectionFailed = error is AuthRetryableFetchException;
          _message = _connectionFailed
              ? 'Unable to connect to CampusGuide. Please check your internet connection and try again.'
              : error.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _connectionFailed = true;
          _message = 'Unable to connect to CampusGuide. Please check your internet connection and try again.';
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  InputDecoration _passwordDecoration(
    String label,
    bool hidden,
    VoidCallback toggle,
  ) => InputDecoration(
    labelText: label,
    prefixIcon: const Icon(Icons.lock_outline),
    suffixIcon: IconButton(
      tooltip: hidden ? 'Show $label' : 'Hide $label',
      onPressed: _busy ? null : toggle,
      icon: Icon(
        hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
      ),
    ),
  );

  Widget _formContents(
    BuildContext context, {
    required bool showBrand,
  }) => AutofillGroup(
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showBrand) ...[const CampusBrand(), const SizedBox(height: 40)],
          Text(
            'STUDENT ACCESS',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.primary, letterSpacing: 1.4),
          ),
          const SizedBox(height: 12),
          Text(
            widget.register ? 'Create Account' : 'Welcome Back',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 12),
          Text(
            widget.register
                ? 'Start your CampusGuide account. Keep the campus information you need, together.'
                : 'A familiar place to find your way, plan your visit and keep your notes.',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 32),
          TextFormField(
            controller: _email,
            enabled: !_busy,
            decoration: const InputDecoration(
              labelText: 'Email address',
              prefixIcon: Icon(Icons.alternate_email_rounded),
            ),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            autofillHints: const [AutofillHints.email],
            validator: (v) =>
                RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v?.trim() ?? '')
                ? null
                : 'Enter a valid email address.',
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _password,
            enabled: !_busy,
            obscureText: _hidePassword,
            decoration: _passwordDecoration(
              'Password',
              _hidePassword,
              () => setState(() => _hidePassword = !_hidePassword),
            ),
            autofillHints: [
              widget.register
                  ? AutofillHints.newPassword
                  : AutofillHints.password,
            ],
            textInputAction: widget.register
                ? TextInputAction.next
                : TextInputAction.done,
            onFieldSubmitted: (_) {
              if (!widget.register) _submit();
            },
            validator: (v) => (v?.isEmpty ?? true)
                ? 'Enter your password.'
                : widget.register && v!.length < 8
                ? 'Use at least 8 characters.'
                : null,
          ),
          if (widget.register) ...[
            const SizedBox(height: 20),
            TextFormField(
              controller: _confirm,
              enabled: !_busy,
              obscureText: _hideConfirm,
              decoration: _passwordDecoration(
                'Confirm password',
                _hideConfirm,
                () => setState(() => _hideConfirm = !_hideConfirm),
              ),
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              validator: (v) => (v?.isEmpty ?? true)
                  ? 'Confirm your password.'
                  : v != _password.text
                  ? 'Passwords do not match.'
                  : null,
            ),
          ],
          if (_message != null ||
              widget.message != null ||
              BackendService.setupDiagnostic != null) ...[
            const SizedBox(height: 20),
            CampusNotice(
              _message ?? widget.message ?? BackendService.setupDiagnostic!,
              key: const ValueKey('auth-message'),
              error: !_success,
            ),
          ],
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _busy || !BackendService.ready || _success
                ? null
                : _submit,
            child: _busy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(widget.register ? 'Create Account' : 'Sign In'),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _busy ? null : _switchPage,
            child: Text(
              widget.register
                  ? 'Already have an account? Login'
                  : "Don't have an account? Register",
              textAlign: TextAlign.center,
            ),
          ),
          if (!_busy && (_connectionFailed || widget.onRetry != null))
            TextButton(
              onPressed: _connectionFailed ? _submit : widget.onRetry,
              child: const Text('Retry Connection'),
            ),
          const SizedBox(height: 24),
          Text(
            'Your saved favorites and personal notes stay private to your account.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: true,
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, c) {
          final wide = c.maxWidth >= 900;
          final padding = c.maxWidth < 360 ? 20.0 : 32.0;
          final form = ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: _formContents(context, showBrand: !wide),
          );
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.all(padding),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (c.maxHeight - 2 * padding).clamp(
                  0,
                  double.infinity,
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(36),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryDark,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const CampusBrand(inverse: true),
                                    const SizedBox(height: 48),
                                    Text(
                                      'Your campus. Your next chapter.',
                                      style: Theme.of(context)
                                          .textTheme
                                          .displaySmall
                                          ?.copyWith(color: Colors.white),
                                    ),
                                    const SizedBox(height: 20),
                                    const Text(
                                      'Find your way, follow student procedures and keep useful details close.',
                                      style: TextStyle(
                                        color: Color(0xFFDCEBE0),
                                        height: 1.6,
                                      ),
                                    ),
                                    const SizedBox(height: 32),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.asset(
                                        'assets/images/DNSC_MAP.jpg',
                                        fit: BoxFit.contain,
                                        semanticLabel: 'DNSC campus map',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 56),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 24),
                                child: form,
                              ),
                            ),
                          ],
                        )
                      : form,
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _SignedInAccount extends StatefulWidget {
  const _SignedInAccount();
  @override
  State<_SignedInAccount> createState() => _SignedInAccountState();
}

class _SignedInAccountState extends State<_SignedInAccount> {
  StreamSubscription<dynamic>? _subscription;
  @override
  void initState() {
    super.initState();
    _subscription = BackendService.client.auth.onAuthStateChange.listen(
      (_) {
        if (mounted) setState(() {});
      },
      onError: (Object _) {
        if (mounted) setState(() {});
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  bool _busy = false;
  String? _error;
  Future<void> _logout() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      // End this device's session; the same account stays usable on other devices.
      await BackendService.client.auth.signOut(scope: SignOutScope.local);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Unable to sign out. Check your connection and retry.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => !BackendService.signedIn
      ? const LoginScreen()
      : Scaffold(
          appBar: AppBar(title: const Text('Student account')),
          body: CampusPage(
            maxWidth: 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PageIntro(
                  eyebrow: 'You are signed in',
                  title: 'Your CampusGuide account',
                  description:
                      'One account for the campus information you keep.',
                ),
                const SizedBox(height: 28),
                CampusSurface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 32,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Email address',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        BackendService.currentUser?.email ??
                            'Email unavailable',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 20),
                      Text(
                        'Use this same account on your other CampusGuide devices. Refresh saved records to see your latest changes.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SectionHeading('Your saved information'),
                ResourceList(
                  children: [
                    ResourceTile(
                      title: 'Favorites',
                      subtitle: 'Places and procedures you have saved.',
                      icon: Icons.star_outline_rounded,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const FavoritesScreen(),
                        ),
                      ),
                    ),
                    ResourceTile(
                      title: 'Personal notes',
                      subtitle: 'Private reminders linked to saved items.',
                      icon: Icons.edit_note_outlined,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const PersonalNotesScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _logout,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 20),
                  label: Text(_busy ? 'Signing out...' : 'Logout'),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  CampusNotice(_error!, error: true),
                ],
              ],
            ),
          ),
        );
}
