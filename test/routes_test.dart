import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/app/routes.dart';

void main() {
  test('every route path is unique', () {
    final paths = appRoutes.map((r) => r.path).toList();
    expect(paths.toSet().length, paths.length);
  });

  test('a URL path picks its own screen, anything unknown falls back to the overview', () {
    for (var i = 0; i < appRoutes.length; i++) {
      expect(routeIndexForPath(appRoutes[i].path), i, reason: appRoutes[i].path);
    }
    expect(routeIndexForPath('nope'), 0);
    expect(routeIndexForPath(null), 0);
  });
}
