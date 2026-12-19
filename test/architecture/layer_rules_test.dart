import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'layer_rules.dart';

List<Violation> check(String path, List<String> imports) =>
    checkFile(SourceFile(path, imports));

void rejects(String path, List<String> imports) {
  expect(check(path, imports), isNotEmpty, reason: '$path importing $imports should be rejected');
}

void allows(String path, List<String> imports) {
  expect(check(path, imports), isEmpty, reason: '$path importing $imports should be allowed');
}

void main() {
  group('the rules reject', () {
    test('domain importing any package', () {
      rejects('lib/features/stay/domain/stay.dart', ['package:any_package/any_package.dart']);
    });

    test('domain importing a platform Dart library', () {
      rejects('lib/features/stay/domain/stay.dart', ['dart:io']);
      rejects('lib/features/stay/domain/stay.dart', ['dart:ui']);
    });

    test('domain importing data or core', () {
      rejects('lib/features/stay/domain/stay.dart', ['../data/stay_dao.dart']);
      rejects('lib/features/stay/domain/stay.dart', ['package:kaiosk/core/di/locator.dart']);
    });

    test('view importing data by relative path', () {
      rejects('lib/features/stay/view/pages/board_page.dart', ['../../data/stay_dao.dart']);
    });

    test('data importing view', () {
      rejects('lib/features/stay/data/stay_dao.dart', ['package:kaiosk/features/stay/view/pages/board_page.dart']);
    });

    test('a feature importing another feature\'s data or view', () {
      rejects('lib/features/stay/data/stay_dao.dart', ['package:kaiosk/features/map/data/place_dao.dart']);
      rejects('lib/features/stay/view/pages/board_page.dart', ['../../../map/view/pages/map_page.dart']);
    });

    test('get_it outside lib/core/di', () {
      rejects('lib/features/stay/view/pages/board_page.dart', ['package:get_it/get_it.dart']);
      rejects('lib/core/router/router.dart', ['package:get_it/get_it.dart']);
    });

    test('a view file outside view/logic, view/pages and view/widgets', () {
      rejects('lib/features/stay/view/board_page.dart', const []);
      rejects('lib/features/stay/view/helpers/format.dart', const []);
    });

    test('a cubit outside view/logic or a page outside view/pages', () {
      rejects('lib/features/stay/view/widgets/board_cubit.dart', const []);
      rejects('lib/features/stay/view/widgets/board_page.dart', const []);
      rejects('lib/features/stay/view/logic/board_view.dart', const []);
    });

    test('a file outside every layer', () {
      rejects('lib/utils/format.dart', const []);
    });
  });

  group('the rules allow', () {
    test('domain depending on pure Dart and any feature\'s domain', () {
      allows('lib/features/stay/domain/stay.dart', ['dart:async', 'dart:math', '../../map/domain/place.dart', 'package:kaiosk/features/stay/domain/guest.dart']);
    });

    test('view and data depending on any feature\'s domain', () {
      allows('lib/features/stay/view/logic/board_cubit.dart', ['package:any_package/any_package.dart', '../../../map/domain/place.dart']);
      allows('lib/features/stay/data/stay_dao.dart', ['package:any_package/any_package.dart', '../domain/stay.dart']);
    });

    test('data and view depending on core', () {
      allows('lib/features/stay/data/stay_dao.dart', ['package:kaiosk/core/database/app_database.dart']);
      allows('lib/features/stay/view/pages/board_page.dart', ['../../../../core/router/routes.dart']);
    });

    test('core and main wiring everything', () {
      allows('lib/core/di/locator.dart', ['package:get_it/get_it.dart', 'package:kaiosk/features/stay/data/stay_dao.dart']);
      allows('lib/main.dart', ['package:get_it/get_it.dart', 'core/router/router.dart']);
    });
  });

  test('lib/ follows the layer rules', () {
    final violations = checkLibrary(Directory('lib'));
    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}
