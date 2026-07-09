import 'package:flutter_test/flutter_test.dart';
import 'package:study_os/core/time/duration_formatter.dart';

void main() {
  group('formatDuration', () {
    test('formats minutes without noise', () {
      expect(formatDuration(const Duration(minutes: 42)), '42 dk');
    });

    test('formats hours and minutes', () {
      expect(
        formatDuration(const Duration(hours: 2, minutes: 7)),
        '2 sa 7 dk',
      );
    });

    test('uses a stable timer representation', () {
      expect(
        formatDuration(
          const Duration(hours: 3, minutes: 4, seconds: 9),
          showSeconds: true,
        ),
        '03:04:09',
      );
    });
  });
}
