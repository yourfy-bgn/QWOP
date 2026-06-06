const _halfWidthKana = <int, String>{
  0xFF66: 'を',
  0xFF67: 'ぁ',
  0xFF68: 'ぃ',
  0xFF69: 'ぅ',
  0xFF6A: 'ぇ',
  0xFF6B: 'ぉ',
  0xFF6C: 'ゃ',
  0xFF6D: 'ゅ',
  0xFF6E: 'ょ',
  0xFF6F: 'っ',
  0xFF70: 'ー',
  0xFF71: 'あ',
  0xFF72: 'い',
  0xFF73: 'う',
  0xFF74: 'え',
  0xFF75: 'お',
  0xFF76: 'か',
  0xFF77: 'き',
  0xFF78: 'く',
  0xFF79: 'け',
  0xFF7A: 'こ',
  0xFF7B: 'さ',
  0xFF7C: 'し',
  0xFF7D: 'す',
  0xFF7E: 'せ',
  0xFF7F: 'そ',
  0xFF80: 'た',
  0xFF81: 'ち',
  0xFF82: 'つ',
  0xFF83: 'て',
  0xFF84: 'と',
  0xFF85: 'な',
  0xFF86: 'に',
  0xFF87: 'ぬ',
  0xFF88: 'ね',
  0xFF89: 'の',
  0xFF8A: 'は',
  0xFF8B: 'ひ',
  0xFF8C: 'ふ',
  0xFF8D: 'へ',
  0xFF8E: 'ほ',
  0xFF8F: 'ま',
  0xFF90: 'み',
  0xFF91: 'む',
  0xFF92: 'め',
  0xFF93: 'も',
  0xFF94: 'や',
  0xFF95: 'ゆ',
  0xFF96: 'よ',
  0xFF97: 'ら',
  0xFF98: 'り',
  0xFF99: 'る',
  0xFF9A: 'れ',
  0xFF9B: 'ろ',
  0xFF9C: 'わ',
  0xFF9D: 'ん',
};

const _voicedKana = <String, String>{
  'う': 'ゔ',
  'か': 'が',
  'き': 'ぎ',
  'く': 'ぐ',
  'け': 'げ',
  'こ': 'ご',
  'さ': 'ざ',
  'し': 'じ',
  'す': 'ず',
  'せ': 'ぜ',
  'そ': 'ぞ',
  'た': 'だ',
  'ち': 'ぢ',
  'つ': 'づ',
  'て': 'で',
  'と': 'ど',
  'は': 'ば',
  'ひ': 'び',
  'ふ': 'ぶ',
  'へ': 'べ',
  'ほ': 'ぼ',
};

const _semiVoicedKana = <String, String>{
  'は': 'ぱ',
  'ひ': 'ぴ',
  'ふ': 'ぷ',
  'へ': 'ぺ',
  'ほ': 'ぽ',
};

String normalizeSearchText(String value) {
  final runes = value.trim().runes.toList();
  final buffer = StringBuffer();

  for (var i = 0; i < runes.length; i++) {
    final codePoint = runes[i];
    if (_isSearchSeparator(codePoint)) continue;

    final halfWidthKana = _halfWidthKana[codePoint];
    if (halfWidthKana != null) {
      final next = i + 1 < runes.length ? runes[i + 1] : null;
      if (next == 0xFF9E) {
        buffer.write(_voicedKana[halfWidthKana] ?? halfWidthKana);
        i++;
      } else if (next == 0xFF9F) {
        buffer.write(_semiVoicedKana[halfWidthKana] ?? halfWidthKana);
        i++;
      } else {
        buffer.write(halfWidthKana);
      }
      continue;
    }

    if (codePoint >= 0x30A1 && codePoint <= 0x30F6) {
      buffer.writeCharCode(codePoint - 0x60);
    } else if (codePoint >= 0xFF01 && codePoint <= 0xFF5E) {
      buffer.writeCharCode(codePoint - 0xFEE0);
    } else {
      buffer.writeCharCode(codePoint);
    }
  }

  return buffer.toString().toLowerCase();
}

bool _isSearchSeparator(int codePoint) {
  return codePoint == 0x20 || codePoint == 0x3000 || codePoint == 0x09 || codePoint == 0x0A || codePoint == 0x0D;
}
