import 'package:flutter/material.dart';

import '../screens/account_screen.dart';

enum _GuestChoice { signIn, createAccount }

Future<void> showGuestAccountPrompt(BuildContext context) async {
  final choice = await showDialog<_GuestChoice>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      scrollable: true,
      title: const Text('Make CampusGuide yours'),
      content: const Text(
        'Sign in or create an account to save favorites and personal notes. '
        'You can explore all campus information as a guest.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, _GuestChoice.signIn),
          child: const Text('Sign In'),
        ),
        TextButton(
          onPressed: () =>
              Navigator.pop(dialogContext, _GuestChoice.createAccount),
          child: const Text('Create an Account'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Continue as Guest'),
        ),
      ],
    ),
  );
  if (choice == null || !context.mounted) return;
  await Navigator.push<void>(
    context,
    MaterialPageRoute(
      builder: (_) =>
          AccountScreen(createAccount: choice == _GuestChoice.createAccount),
    ),
  );
}

class GuestAccountPrompt extends StatelessWidget {
  final String feature;
  final VoidCallback onAccountChanged;
  const GuestAccountPrompt({
    super.key,
    required this.feature,
    required this.onAccountChanged,
  });

  Future<void> _openAccount(BuildContext context, bool createAccount) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => AccountScreen(createAccount: createAccount),
      ),
    );
    if (context.mounted) onAccountChanged();
  }

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Your $feature',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            const Text(
              'Sign in or create an account to keep your favorites and personal notes private and shared across your devices.',
            ),
            const SizedBox(height: 8),
            const Text(
              'All campus information is available without an account.',
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => _openAccount(context, false),
              child: const Text('Sign In'),
            ),
            OutlinedButton(
              onPressed: () => _openAccount(context, true),
              child: const Text('Create an Account'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              child: const Text('Continue as Guest'),
            ),
          ],
        ),
      ),
    ),
  );
}
