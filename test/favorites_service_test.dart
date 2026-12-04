import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:campus_guide/services/favorites_service.dart';

import 'support/fake_backend.dart';

void main() {
  late FakeBackend backend;
  setUp(() {
    backend = FakeBackend();
    SharedPreferences.setMockInitialValues({
      'campusguide_location_favorites': ['LOC004'],
      'campusguide_procedure_favorites': ['PROC004'],
    });
  });
  tearDown(() => backend.dispose());
  test('unauthenticated favorites reject access without exposing or deleting legacy device data', () async {
    await expectLater(
      FavoritesService.getLocationFavorites(),
      throwsStateError,
    );
    await expectLater(
      FavoritesService.addLocationFavorite('LOC001'),
      throwsStateError,
    );
    await expectLater(
      FavoritesService.removeProcedureFavorite('PROC004'),
      throwsStateError,
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('campusguide_location_favorites'), ['LOC004']);
    expect(prefs.getStringList('campusguide_procedure_favorites'), ['PROC004']);
    expect(backend.reads, 0);
    expect(backend.writes, 0);
  });
  test('authenticated duplicate and concurrent favorites use cloud records without importing legacy data', () async {
    await backend.signIn();
    await Future.wait([
      FavoritesService.addLocationFavorite('LOC002'),
      FavoritesService.addLocationFavorite('LOC002'),
      FavoritesService.addProcedureFavorite('PROC001'),
    ]);
    expect(await FavoritesService.getLocationFavorites(), {'LOC001', 'LOC002'});
    expect(await FavoritesService.getProcedureFavorites(), {'PROC001'});
    await FavoritesService.toggleLocationFavorite('LOC001');
    expect(await FavoritesService.getLocationFavorites(), {'LOC002'});
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('campusguide_location_favorites'), ['LOC004']);
    expect(prefs.getStringList('campusguide_procedure_favorites'), ['PROC004']);
  });
  test('queued mutations remain bound to the initiating account', () async {
    await backend.signIn();
    final change = FavoritesService.addLocationFavorite('LOC003');
    final expectation = expectLater(change, throwsStateError);
    // Change owners synchronously before the serialized operation starts.
    await backend.signIn(FakeBackend.b);
    await expectation;
    expect(backend.favorites[FakeBackend.b], {'LOC002'});
  });
}
