import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/backend_service.dart';
import '../widgets/campus_ui.dart';
import '../theme/app_colors.dart';
import 'profile_screen.dart';

/// Existing account entry point remains compatible with all current links.
class AccountScreen extends StatelessWidget {
  final bool createAccount;
  const AccountScreen({super.key, this.createAccount = false});
  @override
  Widget build(BuildContext context) => BackendService.signedIn
      ? const ProfileScreen()
      : createAccount
      ? const RegisterScreen()
      : const LoginScreen();
}

class LoginScreen extends StatelessWidget {
  final String? message;
  final bool messageIsSuccess;
  final VoidCallback? onRetry;
  const LoginScreen({
    super.key,
    this.message,
    this.messageIsSuccess = false,
    this.onRetry,
  });
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String?>(
    valueListenable: BackendService.logoutNotice,
    builder: (context, notice, _) => _AuthenticationForm(
      key: const ValueKey('login'),
      register: false,
      message: message ?? notice,
      messageIsSuccess: message != null && messageIsSuccess,
      onRetry: onRetry,
    ),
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
  final bool messageIsSuccess;
  final VoidCallback? onRetry;
  const _AuthenticationForm({
    super.key,
    required this.register,
    this.loginBelow = false,
    this.message,
    this.messageIsSuccess = false,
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
    BackendService.logoutNotice.value = null;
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
              ? BackendService.connectionMessage
              : error.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _connectionFailed = true;
          _message = BackendService.connectionMessage;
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
              error: _message != null ? !_success : !widget.messageIsSuccess,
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
