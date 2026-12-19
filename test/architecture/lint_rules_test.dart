import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the kaiosk_lints rules pass their own tests', () async {
    final run = await Process.run('dart', ['test'], workingDirectory: 'packages/kaiosk_lints', runInShell: true);
    expect(run.exitCode, 0, reason: '${run.stdout}\n${run.stderr}');
  }, timeout: const Timeout(Duration(minutes: 5)));
}
