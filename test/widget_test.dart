import 'package:flutter_test/flutter_test.dart';
import 'package:voca/core/utils/formatting.dart';

void main() {
  test('duration formats minutes into human-readable text', () {
    expect(Fmt.duration(45), '45m');
    expect(Fmt.duration(60), '1h');
    expect(Fmt.duration(90), '1h 30m');
    expect(Fmt.duration(0), '');
    expect(Fmt.duration(null), '');
  });
}
