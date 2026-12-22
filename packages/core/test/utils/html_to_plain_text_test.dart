import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HtmlToPlainText', () {
    test('strips HTML tags and preserves non-clickable URLs and line breaks', () {
      const html =
          '<p>VIEW :<br><a href="https://brilliantpala.org/wp-content/uploads/2026/10/nift-2110.jpeg">https://brilliantpala.org/wp-content/uploads/2026/10/nift-2110.jpeg</a></p><p>Notes &amp; Updates &#39;2027&#39;</p>';

      expect(
        HtmlToPlainText.convert(html),
        'VIEW :\nhttps://brilliantpala.org/wp-content/uploads/2026/10/nift-2110.jpeg\n\nNotes & Updates \'2027\'',
      );
    });

    test('preserves target URL when anchor label hides the URL', () {
      expect(
        HtmlToPlainText.convert(
          '<p>Apply via <a href="https://brilliantpala.org/test">Portal</a></p>',
        ),
        'Apply via Portal (https://brilliantpala.org/test)',
      );
    });

    test('decodes named, decimal, and hex HTML entities', () {
      expect(
        HtmlToPlainText.decodeEntities(
          'A&nbsp;&amp;&nbsp;B &lt;1&gt; &#65; &#x42;',
        ),
        'A & B <1> A B',
      );
    });
  });
}
