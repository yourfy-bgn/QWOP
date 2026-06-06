import 'package:flutter_test/flutter_test.dart';

import 'package:mikke/main.dart';

void main() {
  test('app widget can be constructed', () {
    expect(const MikkeApp(), isA<MikkeApp>());
  });
}
