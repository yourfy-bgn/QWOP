import 'package:flutter_test/flutter_test.dart';
import 'package:mikke/utils/search_normalizer.dart';

void main() {
  test('normalizes hiragana and katakana', () {
    expect(normalizeSearchText('ハンコ'), normalizeSearchText('はんこ'));
    expect(normalizeSearchText('カギ'), normalizeSearchText('かぎ'));
  });

  test('normalizes half width katakana', () {
    expect(normalizeSearchText('ｶﾀｶﾅ'), normalizeSearchText('カタカナ'));
    expect(normalizeSearchText('ﾊﾝｺ'), normalizeSearchText('ハンコ'));
    expect(normalizeSearchText('ｶﾞｷﾞｸﾞｹﾞｺﾞ'), normalizeSearchText('ガギグゲゴ'));
  });

  test('normalizes full width alphanumeric characters', () {
    expect(normalizeSearchText('ＡＢＣ１２３'), normalizeSearchText('abc123'));
  });
}
