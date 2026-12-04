import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:campus_guide/services/favorites_service.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test(
    'duplicate favorites are prevented and original storage keys preserved',
    () async {
      await FavoritesService.addLocationFavorite('LOC001');
      await FavoritesService.addLocationFavorite('LOC001');
      expect(await FavoritesService.getLocationFavorites(), {'LOC001'});
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('campusguide_location_favorites'), ['LOC001']);
    },
  );
  test(
    'concurrent writes retain both records and remain separated by kind',
    () async {
      await Future.wait([
        FavoritesService.addLocationFavorite('LOC001'),
        FavoritesService.addLocationFavorite('LOC002'),
        FavoritesService.addProcedureFavorite('PROC001'),
      ]);
      expect(await FavoritesService.getLocationFavorites(), {
        'LOC001',
        'LOC002',
      });
      expect(await FavoritesService.getProcedureFavorites(), {'PROC001'});
      await FavoritesService.toggleLocationFavorite('LOC001');
      expect(await FavoritesService.getLocationFavorites(), {'LOC002'});
      await FavoritesService.removeProcedureFavorite('PROC001');
      expect(await FavoritesService.getProcedureFavorites(), isEmpty);
    },
  );
}
