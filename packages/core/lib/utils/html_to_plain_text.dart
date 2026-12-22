/// Converts HTML content into readable plain text with URLs kept strictly as
/// non-clickable text.
class HtmlToPlainText {
  HtmlToPlainText._();

  /// Strips HTML markup while preserving line breaks and visible HTTP(S) URLs.
  static String convert(String html) {
    if (html.trim().isEmpty) return '';

    var text = html.replaceAll('\r\n', '\n').replaceAll('\r', '\n');

    // Remove non-visual blocks first.
    text = text.replaceAll(
      RegExp(r'<(script|style)\b[^>]*>[\s\S]*?</\1>', caseSensitive: false),
      '',
    );

    // Keep link target URLs visible when anchor text differs from href.
    text = text.replaceAllMapped(
      RegExp(
        r'''<a\b[^>]*href\s*=\s*["']([^"']+)["'][^>]*>([\s\S]*?)</a>''',
        caseSensitive: false,
      ),
      (match) {
        final href = (match.group(1) ?? '').trim();
        final label = (match.group(2) ?? '')
            .replaceAll(RegExp(r'<[^>]+>'), '')
            .trim();
        if (href.startsWith('http://') || href.startsWith('https://')) {
          if (label.isEmpty || label == href || label.contains(href)) {
            return href;
          }
          return '$label ($href)';
        }
        return label.isNotEmpty ? label : href;
      },
    );

    text = text
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</li>', caseSensitive: false), '\n')
        .replaceAll(
          RegExp(r'</(p|div|h[1-6]|tr)>', caseSensitive: false),
          '\n\n',
        )
        .replaceAll(RegExp(r'<[^>]*>', multiLine: true), '');

    text = decodeEntities(text);

    return text
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r' *\n *'), '\n')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  /// Decodes common named and numeric HTML entities in [input].
  static String decodeEntities(String input) {
    var result = input
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'");

    result = result.replaceAllMapped(RegExp(r'&#(\d+);'), (match) {
      final code = int.tryParse(match.group(1) ?? '');
      if (code == null || code <= 0 || code > 0x10FFFF) {
        return match.group(0) ?? '';
      }
      return String.fromCharCode(code);
    });

    result = result.replaceAllMapped(RegExp(r'&#x([0-9a-fA-F]+);'), (match) {
      final code = int.tryParse(match.group(1) ?? '', radix: 16);
      if (code == null || code <= 0 || code > 0x10FFFF) {
        return match.group(0) ?? '';
      }
      return String.fromCharCode(code);
    });

    return result;
  }
}
