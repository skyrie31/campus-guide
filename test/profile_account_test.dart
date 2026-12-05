import 'dart:convert';
import 'dart:typed_data';

import 'package:campus_guide/screens/account_screen.dart';
import 'package:campus_guide/services/profile_service.dart';
import 'package:campus_guide/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_backend.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeBackend backend;
  setUp(() {
    backend = FakeBackend();
  });
  tearDown(() async {
    await backend.dispose();
  });
  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await backend.signIn();
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const AccountScreen()),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'real authenticated fields edit, cancel/unsaved, save and refresh without touching favorites',
    (tester) async {
      await open(tester);
      expect(find.text('Student A'), findsOneWidget);
      expect(find.text('Alex'), findsWidgets);
      await tap(tester, find.widgetWithText(OutlinedButton, 'Edit Profile'));
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full name'),
        'Updated Student',
      );
      await tap(tester, find.widgetWithText(TextButton, 'Cancel'));
      expect(find.text('Discard unsaved changes?'), findsOneWidget);
      await tap(tester, find.widgetWithText(TextButton, 'Cancel').last);
      expect(find.widgetWithText(TextFormField, 'Full name'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Preferred display name'),
        'Updated name',
      );
      await tap(tester, find.widgetWithText(FilledButton, 'Save Changes'));
      expect(backend.profiles[FakeBackend.a]!['display_name'], 'Updated name');
      expect(backend.profileWrites, 1);
      expect(find.text('Profile changes saved.'), findsOneWidget);
      expect(backend.favorites[FakeBackend.a], {'LOC001'});
      backend.profiles[FakeBackend.a]!['display_name'] = 'Changed on web';
      await tap(tester, find.byTooltip('Refresh account'));
      expect(find.text('Changed on web'), findsWidgets);
    },
  );
  testWidgets(
    'logout Cancel preserves session and confirmed logout clears private profile cache',
    (tester) async {
      await open(tester);
      await tap(tester, find.widgetWithText(OutlinedButton, 'Log out'));
      expect(find.text(logoutTitle), findsOneWidget);
      expect(find.text(logoutMessage), findsOneWidget);
      await tap(tester, find.widgetWithText(TextButton, 'Cancel'));
      expect(backend.logoutRequests, 0);
      await tap(tester, find.widgetWithText(OutlinedButton, 'Log out'));
      await tap(tester, find.widgetWithText(FilledButton, 'Log out'));
      expect(backend.logoutRequests, 1);
      expect(ProfileService.state.value.profile, isNull);
      expect(find.text('Welcome Back'), findsOneWidget);
      expect(backend.notes[FakeBackend.a], isNotEmpty);
    },
  );
  testWidgets(
    'failed remote logout reports error after SDK clears the device session',
    (tester) async {
      await open(tester);
      backend.rejectLogout = true;
      await tap(tester, find.widgetWithText(OutlinedButton, 'Log out'));
      await tap(tester, find.widgetWithText(FilledButton, 'Log out'));
      expect(
        find.text(
          'You are signed out on this device, but remote sign-out could not be confirmed. Check your connection before signing in again.',
        ),
        findsOneWidget,
      );
      expect(backend.client.auth.currentSession, isNull);
    },
  );
  testWidgets(
    'password and email updates reauthenticate, validate and send the SDK attributes',
    (tester) async {
      await open(tester);
      await tap(tester, find.widgetWithText(OutlinedButton, 'Change password'));
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Current password'),
        'x' * 12,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'New password'),
        'y' * 12,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm new password'),
        'z' * 12,
      );
      await tap(tester, find.widgetWithText(FilledButton, 'Save Changes'));
      expect(backend.securityWrites, 0);
      expect(find.text('Passwords do not match.'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm new password'),
        'y' * 12,
      );
      await tap(tester, find.widgetWithText(FilledButton, 'Save Changes'));
      expect(backend.securityWrites, 1);
      expect(backend.lastSecurityUpdate!['current_password'], 'x' * 12);
      await tap(
        tester,
        find.widgetWithText(OutlinedButton, 'Update email address'),
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Current password'),
        'x' * 12,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'New email address'),
        'updated@example.invalid',
      );
      await tap(tester, find.widgetWithText(FilledButton, 'Save Changes'));
      expect(backend.lastSecurityUpdate!['email'], 'updated@example.invalid');
      expect(
        find.textContaining('Check the confirmation emails'),
        findsOneWidget,
      );
      expect(backend.client.auth.currentUser!.email, 'a@example.invalid');
    },
  );
  testWidgets(
    'account/editor fit small, keyboard-like, landscape and tablet layouts',
    (tester) async {
      await open(tester);
      for (final size in [
        const Size(320, 568),
        const Size(390, 420),
        const Size(844, 390),
        const Size(768, 1024),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        await tap(tester, find.widgetWithText(OutlinedButton, 'Edit Profile'));
        await tap(tester, find.widgetWithText(TextButton, 'Cancel'));
        expect(tester.takeException(), isNull);
      }
    },
  );
  testWidgets(
    'avatar upload/removal and failed profile save clean up only the owner image',
    (tester) async {
      await open(tester);
      final bytes = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAIAAABLbSncAAAACXBIWXMAAAPoAAAD6AG1e1JrAAAAEUlEQVQImWMQCbHGihiGlgQA4ukoweuvbKMAAAAASUVORK5CYII=',
      );
      await tester.runAsync(() async {
        await ProfileService.save(
          ProfileService.state.value.profile!,
          'Student A',
          'Alex',
          bytes,
          false,
        );
        expect(backend.avatars.length, 1);
        await ProfileService.save(
          ProfileService.state.value.profile!,
          'Student A',
          'Alex',
          null,
          true,
        );
        expect(backend.avatars, isEmpty);
        backend.rejectProfileSave = true;
        await expectLater(
          ProfileService.save(
            ProfileService.state.value.profile!,
            'Student A',
            'Alex',
            bytes,
            false,
          ),
          throwsA(anything),
        );
        expect(backend.avatars, isEmpty);
      });
      expect(
        () => ProfileService.imageType(Uint8List(maxAvatarBytes + 1)),
        throwsFormatException,
      );
      expect(
        () =>
            ProfileService.imageType(Uint8List.fromList(utf8.encode('<svg>'))),
        throwsFormatException,
      );
    },
  );
  test('profile/image validation and cross-owner binding reject unauthorized edits', () async {
    expect(() => ProfileService.validateNames('', ''), throwsFormatException);
    expect(
      () => ProfileService.ownPath(
        FakeBackend.a,
        '${FakeBackend.b}/10000000-0000-4000-8000-000000000001.png',
      ),
      throwsFormatException,
    );
    await backend.signIn();
    ProfileService.bind();
    await ProfileService.refresh();
    final previous = ProfileService.state.value.profile!;
    await backend.signIn(FakeBackend.b);
    await expectLater(
      ProfileService.save(previous, 'Forged', '', null, false),
      throwsStateError,
    );
    expect(backend.profileWrites, 0);
  });
}
