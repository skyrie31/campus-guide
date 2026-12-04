import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/backend_service.dart';
import '../widgets/responsive_content.dart';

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

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: true,
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.all(constraints.maxWidth < 360 ? 16 : 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AutofillGroup(
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: constraints.maxHeight > 700 ? 32 : 8),
                      Center(
                        child: Image.asset(
                          'assets/images/campus_guide_logo.png',
                          width: 80,
                          height: 80,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'CampusGuide',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        widget.register ? 'Create Account' : 'Welcome Back',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.register
                            ? 'Create your student account to save campus favorites and private notes.'
                            : 'Sign in to keep your campus favorites and personal notes with you.',
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _email,
                        enabled: !_busy,
                        decoration: const InputDecoration(
                          labelText: 'Email address',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        autofillHints: const [AutofillHints.email],
                        validator: (v) =>
                            RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                .hasMatch(v?.trim() ?? '')
                            ? null
                            : 'Enter a valid email address.',
                      ),
                      const SizedBox(height: 16),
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
                        const SizedBox(height: 16),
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
                        const SizedBox(height: 16),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            _message ??
                                widget.message ??
                                BackendService.setupDiagnostic!,
                            key: const ValueKey('auth-message'),
                            style: TextStyle(
                              color: _success
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _busy || !BackendService.ready || _success
                            ? null
                            : _submit,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: _busy
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  widget.register
                                      ? 'Create Account'
                                      : 'Sign In',
                                  textAlign: TextAlign.center,
                                ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _busy ? null : _switchPage,
                        child: Text(
                          widget.register
                              ? 'Already have an account? Login'
                              : "Don't have an account? Register",
                          textAlign: TextAlign.center,
                        ),
                      ),
                      if (!_busy &&
                          (_connectionFailed || widget.onRetry != null))
                        TextButton(
                          onPressed: _connectionFailed
                              ? _submit
                              : widget.onRetry,
                          child: const Text('Retry Connection'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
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
          body: ResponsiveContent(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Your account',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  Text(BackendService.currentUser?.email ?? ''),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _busy ? null : _logout,
                    child: Text(_busy ? 'Signing out...' : 'Logout'),
                  ),
                  if (_error != null) Text(_error!),
                ],
              ),
            ),
          ),
        );
}
