import 'package:flutter_test/flutter_test.dart';
import 'package:fileflow/utils/formatters.dart';

void main() {
  group('formatBytes', () {
    test('formats bytes', () => expect(formatBytes(512), '512 B'));
    test('formats kilobytes', () => expect(formatBytes(1024), '1.0 KB'));
    test('formats megabytes', () => expect(formatBytes(1048576), '1.0 MB'));
  });

  test('formatDate uses day/month/year', () {
    expect(formatDate(DateTime(2026, 12, 24)), '24/12/2026');
  });
}
