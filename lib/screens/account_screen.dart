import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/backend_service.dart';

class AccountScreen extends StatefulWidget {
  final bool createAccount;
  const AccountScreen({super.key, this.createAccount = false});
  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signup = false, _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _signup = widget.createAccount;
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final user = BackendService.client.auth.currentUser;
    if (user == null && !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final auth = BackendService.client.auth;
      if (user != null) {
        await auth.signOut();
      } else if (_signup) {
        await auth.signUp(email: _email.text.trim(), password: _password.text);
        if (mounted) {
          setState(
            () => _message =
                'Check your email to confirm your account, then log in.',
          );
        }
      } else {
        await auth.signInWithPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
      }
      if (mounted && (!_signup || user != null)) Navigator.pop(context);
    } on AuthException catch (e) {
      if (mounted) setState(() => _message = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _message =
              'Account request failed. Check your connection and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = BackendService.configured
        ? BackendService.client.auth.currentUser
        : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Student account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: !BackendService.configured
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Account services are not configured yet. You can still explore all campus information as a guest.',
                      ),
                      TextButton(
                        onPressed: () =>
                            Navigator.of(context)
                                .popUntil((route) => route.isFirst),
                        child: const Text('Continue as Guest'),
                      ),
                    ],
                  )
                : Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          user == null
                              ? (_signup
                                    ? 'Create an account'
                                    : 'Welcome, student')
                              : 'Signed in as ${user.email}',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 16),
                        if (user == null) ...[
                          TextFormField(
                            controller: _email,
                            decoration: const InputDecoration(
                              labelText: 'Email address',
                            ),
                            keyboardType: TextInputType.emailAddress,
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
                            decoration: const InputDecoration(
                              labelText: 'Password',
                            ),
                            obscureText: true,
                            validator: (v) =>
                                (v?.length ?? 0) >= (_signup ? 8 : 1)
                                ? null
                                : 'Use at least ${_signup ? 8 : 1} characters.',
                          ),
                          if (_signup) ...[
                            const SizedBox(height: 16),
                            TextFormField(
                              decoration: const InputDecoration(
                                labelText: 'Confirm password',
                              ),
                              obscureText: true,
                              validator: (v) => v == _password.text
                                  ? null
                                  : 'Passwords do not match.',
                            ),
                          ],
                        ],
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: _busy ? null : _submit,
                          child: Text(
                            _busy
                                ? 'Please wait…'
                                : user != null
                                ? 'Log out'
                                : _signup
                                ? 'Create account'
                                : 'Log in',
                          ),
                        ),
                        if (user == null)
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => setState(() {
                                    _signup = !_signup;
                                    _message = null;
                                  }),
                            child: Text(
                              _signup
                                  ? 'Already registered? Log in'
                                  : 'Create an account',
                            ),
                          ),
                        if (_message != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Text(_message!, semanticsLabel: _message),
                          ),
                        if (user == null)
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () =>
                                      Navigator.of(context)
                                          .popUntil((route) => route.isFirst),
                            child: const Text('Continue as Guest'),
                          ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
