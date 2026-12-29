import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:url_launcher/url_launcher.dart';
import '../design/design_provider.dart';
import '../design/design_config.dart';
import '../data/config/app_config.dart';
import '../data/services/sentry_service.dart';
import '../localization/l10n_helper.dart';
import 'app_loading_indicator.dart';
import 'app_iframe_view.dart';
import 'app_toast.dart';

/// Native HTML + LaTeX renderer.
///
/// Features:
/// - Proper inline LaTeX rendering
/// - Proper block equations
/// - Browser-like spacing
/// - Reduced excessive newlines
/// - Native Flutter rendering (no WebView)
/// - Horizontal scroll for large equations
class AppHtmlV2 extends StatelessWidget {
  const AppHtmlV2({
    super.key,
    required this.data,
    this.backgroundColor,
    this.textColor,
    this.fontSize = 16,
    this.fontWeight,
    this.textHeight,
    this.padding = EdgeInsets.zero,
    this.maxLines,
    this.disableImageZoom = false,
    this.baseUrl,
  });

  final String data;
  final Color? backgroundColor;
  final Color? textColor;
  final double fontSize;
  final FontWeight? fontWeight;
  final double? textHeight;
  final EdgeInsets padding;
  final int? maxLines;
  final bool disableImageZoom;

  /// Optional base URL used to resolve relative image/link paths in HTML.
  /// Only pass this when the HTML content originates from a remote source
  /// that uses relative URLs (e.g. QOTD questions from the API).
  final Uri? baseUrl;

  /// Parses numeric `width` and `height` HTML attributes into an aspect ratio.
  ///
  /// Returns [defaultRatio] (16:9) if attributes are null, non-numeric,
  /// zero/negative, or percentages (e.g. `width="100%"`).
  static double parseAspectRatio(
    String? width,
    String? height, {
    double defaultRatio = 16 / 9,
  }) {
    if (width != null && height != null) {
      final w = double.tryParse(width.trim());
      final h = double.tryParse(height.trim());
      if (w != null && h != null && w > 0 && h > 0) {
        return w / h;
      }
    }
    return defaultRatio;
  }

  @visibleForTesting
  static String sanitizeHtml(String html) {
    var res = html;

    // 1. Strip <script> tags entirely (tag + content)
    res = res.replaceAll(
      RegExp(r'<script[^>]*>[\s\S]*?</script>', caseSensitive: false),
      '',
    );

    // 2. Strip event handlers (e.g. onload, onclick, onerror)
    // Handles all HTML5 attribute separators (space, tab, newline, CR, FF,
    // slash, period, colon) and quoted/unquoted attribute values.
    res = res.replaceAll(
      RegExp(
        r'[\x20\x09\x0a\x0c\x0d\x2f\x2e\x3a]on[a-zA-Z]+'
        r'\x20*=(?:\x22[^\x22]*\x22|\x27[^\x27]*\x27'
        r'|[^\x20\x09\x0a\x0c\x0d\x22\x27>]+)',
        caseSensitive: false,
      ),
      '',
    );

    // 3. Strip the jаvascript: URI scheme in href, src, srcdoc
    // Handles all HTML5 attribute separators and quoted/unquoted values.
    res = res.replaceAllMapped(
      RegExp(
        r'[\x20\x09\x0a\x0c\x0d\x2f\x2e\x3a](href|src|srcdoc)'
        r'\x20*=\x20*(?:\x22javascript:[^\x22]*\x22'
        r'|\x27javascript:[^\x27]*\x27'
        r'|javascript:[^\x20\x09\x0a\x0c\x0d>]*)',
        caseSensitive: false,
      ),
      (m) => '',
    );

    // 4. Strip unquoted inline style attributes entirely.
    // Unquoted CSS can't be parsed reliably with regex, so we remove the
    // entire attribute to prevent prohibited properties from passing through.
    res = res.replaceAll(
      RegExp(
        r'[\x20\x09\x0a\x0c\x0d\x2f\x2e\x3a]style'
        r'\x20*=\x20*[^\x20\x09\x0a\x0c\x0d\x22\x27>]+',
        caseSensitive: false,
      ),
      '',
    );

    // 5. Clean quoted inline style attributes — remove prohibited properties
    res = res.replaceAllMapped(
      RegExp(r'''style\s*=\s*(["'])(.*?)\1''', caseSensitive: false),
      (m) {
        final styleVal = m[2] ?? '';
        final cleanProperties = styleVal
            .split(';')
            .map((prop) {
              final parts = prop.split(':');
              if (parts.length < 2) return prop;
              final key = parts[0].trim().toLowerCase();
              const prohibited = {
                'font-family',
                'color',
                'background-color',
                'background',
                'position',
                'top',
                'left',
                'right',
                'bottom',
                'z-index',
              };
              if (prohibited.contains(key)) return '';
              return prop;
            })
            .where((p) => p.trim().isNotEmpty)
            .join(';');

        return cleanProperties.trim().isEmpty
            ? ''
            : 'style=${m[1]}$cleanProperties${m[1]}';
      },
    );

    // 6. Strip legacy height attributes from table tags (table, thead, tbody, tfoot, tr, td, th)
    res = res.replaceAllMapped(
      RegExp(
        r'(<(?:table|thead|tbody|tfoot|tr|td|th)\b[^>]*?)[\x20\x09\x0a\x0c\x0d]height\s*=\s*(?:\x22[^\x22]*\x22|\x27[^\x27]*\x27|[^\x20\x09\x0a\x0c\x0d>]+)',
        caseSensitive: false,
      ),
      (m) => m[1]!,
    );

    // 7. Strip restrictive height and line-height styles from table tags
    res = res.replaceAllMapped(
      RegExp(
        r'''(<(?:table|thead|tbody|tfoot|tr|td|th)\b[^>]*?(?<![\w-])style\s*=\s*)(["'])(.*?)\2''',
        caseSensitive: false,
        dotAll: true,
      ),
      (m) {
        final prefix = m[1]!;
        final quote = m[2]!;
        final styleVal = m[3] ?? '';
        final clean = styleVal
            .split(';')
            .map((prop) {
              final parts = prop.split(':');
              if (parts.length < 2) return prop;
              final key = parts[0].trim().toLowerCase();
              if (key == 'height' ||
                  key == 'min-height' ||
                  key == 'max-height' ||
                  key == 'line-height') {
                return '';
              }
              return prop;
            })
            .where((p) => p.trim().isNotEmpty)
            .join(';');

        return clean.trim().isEmpty
            ? prefix.replaceFirst(RegExp(r'\s*style\s*=\s*$'), '')
            : '$prefix$quote$clean$quote';
      },
    );

    return res;
  }

  Future<bool> _handleTapUrl(BuildContext context, String url) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty || trimmed == '#') return false;

    final uri = Uri.tryParse(trimmed);
    final scheme = uri?.scheme.toLowerCase();
    if (uri == null || (scheme != 'http' && scheme != 'https')) {
      return false;
    }

    var launched = false;
    try {
      launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e, st) {
      SentryService().captureException(
        e,
        stackTrace: st,
        tags: const {'feature': 'app_html_v2_external_launch'},
      );
      launched = false;
    }

    if (!launched && context.mounted) {
      AppToast.show(
        context,
        message: L10n.of(context).couldNotOpenLink,
        isError: true,
      );
    }

    // Mark the tap as handled even if launching fails, since we already
    // surfaced an error toast to the user.
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);

    final effectiveTextColor = textColor ?? design.colors.textPrimary;

    final processedData = _preprocessMath(sanitizeHtml(data));

    return Padding(
      padding: padding,
      child: HtmlWidget(
        processedData,
        baseUrl: baseUrl,

        onTapUrl: (url) => _handleTapUrl(context, url),

        onTapImage: disableImageZoom
            ? null
            : (metadata) {
                final sources = metadata.sources;
                if (sources.isNotEmpty) {
                  final url = sources.first.url;
                  _showZoomableImage(context, url, design);
                }
              },

        customWidgetBuilder: (element) {
          if (element.localName == 'iframe') {
            final src = element.attributes['src'];
            if (src != null && AppIframeView.isSupportedUrl(src)) {
              final aspectRatio = parseAspectRatio(
                element.attributes['width'],
                element.attributes['height'],
              );

              return Padding(
                padding: EdgeInsets.symmetric(vertical: design.spacing.sm),
                child: AppIframeView(
                  src: src.trim(),
                  aspectRatio: aspectRatio,
                  baseUrl: baseUrl?.toString(),
                ),
              );
            }
            return const SizedBox.shrink();
          }
          return null;
        },

        factoryBuilder: () => _MathWidgetFactory(
          textColor: effectiveTextColor,
          fontSize: fontSize,
          fontWeight: fontWeight,
          maxWidth: MediaQuery.of(context).size.width - 64,
        ),

        onErrorBuilder: (context, element, error) => Container(
          padding: EdgeInsets.all(design.spacing.xs),
          decoration: BoxDecoration(
            color: design.colors.surfaceVariant,
            borderRadius: BorderRadius.circular(design.radius.sm),
          ),
          child: Icon(
            LucideIcons.imageOff,
            size: 16,
            color: design.colors.textTertiary,
          ),
        ),

        onLoadingBuilder: (context, element, progress) {
          final widthAttr = element.attributes['width'];
          final heightAttr = element.attributes['height'];

          double? w = widthAttr != null ? double.tryParse(widthAttr) : null;
          double? h = heightAttr != null ? double.tryParse(heightAttr) : null;

          final decoration = BoxDecoration(
            color: design.colors.surfaceVariant,
            borderRadius: BorderRadius.circular(design.radius.md),
          );

          Widget placeholder;
          if (w != null && h != null && w > 0 && h > 0) {
            placeholder = AspectRatio(
              aspectRatio: w / h,
              child: Container(decoration: decoration),
            );
          } else {
            placeholder = SizedBox(
              width: double.infinity,
              height: h ?? 250,
              child: Container(decoration: decoration),
            );
          }

          return Padding(
            padding: EdgeInsets.symmetric(vertical: design.spacing.md),
            child: Skeletonizer(
              enabled: true,
              child: Skeleton.replace(child: placeholder),
            ),
          );
        },

        textStyle: design.typography.body.copyWith(
          color: effectiveTextColor,
          fontSize: fontSize,
          fontWeight: fontWeight,
          height: textHeight ?? 1.35,
        ),

        customStylesBuilder: (element) {
          final tag = element.localName;

          Map<String, String>? styles;
          var insideLi = false;
          var parent = element.parent;

          while (parent != null) {
            if (parent.localName == 'li') {
              insideLi = true;
              break;
            }

            parent = parent.parent;
          }

          if (tag == 'p') {
            styles = {'margin': insideLi ? '0' : '0 0 14px 0'};
          } else if (tag == 'div') {
            styles = {'margin': '0'};
          } else if (tag == 'ol' || tag == 'ul') {
            styles = {'margin': '0 0 8px 0', 'padding-left': '20px'};
          } else if (tag == 'li') {
            styles = {'margin': '0 0 4px 0'};
          } else if (tag == 'table') {
            styles = {
              'border-collapse': 'collapse',
              'width': '100%',
              'margin': '8px 0',
            };
          } else if (tag == 'td' || tag == 'th') {
            styles = {'border': '1px solid currentColor', 'padding': '6px'};
          } else if (tag == 'img') {
            styles = {'max-width': '100%'};
          }

          if (tag != 'math-tex') {
            (styles ??= <String, String>{})['font-size'] = '${fontSize}px';
          }

          if (maxLines != null &&
              (tag == 'p' ||
                  tag == 'div' ||
                  tag == 'li' ||
                  tag == 'span' ||
                  tag == 'h1' ||
                  tag == 'h2' ||
                  tag == 'h3' ||
                  tag == 'h4' ||
                  tag == 'h5' ||
                  tag == 'h6')) {
            styles ??= <String, String>{};
            styles['max-lines'] = maxLines.toString();
            styles['text-overflow'] = 'ellipsis';
          }

          return styles;
        },
      ),
    );
  }

  void _showZoomableImage(
    BuildContext context,
    String url,
    DesignConfig design,
  ) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: true,
        barrierColor: design.colors.overlay.withValues(alpha: 0.8),
        pageBuilder: (context, animation, secondaryAnimation) {
          return FadeTransition(
            opacity: animation,
            child: _ZoomableImageViewer(imageUrl: url, design: design),
          );
        },
      ),
    );
  }

  /// Converts LaTeX delimiters into custom math-tex tags.
  ///
  /// Handles all delimiter variants the API may produce:
  ///
  /// BLOCK math:
  ///   - $$ ... $$
  ///   - \[ ... \]         (proper)
  ///   - [ \n ... \n ]     (bare brackets, multiline — common LLM output)
  ///
  /// INLINE math:
  ///   - \( ... \)         (proper)
  ///   - $ ... $           (single dollar, skips currency like $5)
  ///   - ( \cmd ... )      (bare parens starting with a LaTeX command)
  ///
  /// Order matters:
  ///   All BLOCK patterns are processed first, then INLINE.
  ///   Bare paren detection runs only on text outside already-converted tags
  ///   to prevent nested math-tex tags inside block equations.
  String _preprocessMath(String html) {
    var res = html;

    // ── PASS 0: STRIP MS WORD INLINE FONTS & STYLES ─────────────────────────

    // 1. Strip <style> blocks entirely (contains .MsoNormal etc.)
    res = res.replaceAll(
      RegExp(r'<style[^>]*>[\s\S]*?</style>', caseSensitive: false),
      '',
    );

    // 2. Strip only size from legacy <font> tags (preserve color and face)
    res = res.replaceAllMapped(
      RegExp(r'''<font([^>]*)>''', caseSensitive: false),
      (m) {
        String attrs = m[1] ?? '';
        attrs = attrs.replaceAll(
          RegExp(
            r'''size\s*=\s*(?:["'][^"']*["']|\S+)''',
            caseSensitive: false,
          ),
          '',
        );
        return '<font$attrs>';
      },
    );

    // 3. Strip only font-size from inline styles (preserve color and font-family)
    res = res.replaceAllMapped(
      RegExp(r'''style\s*=\s*(["'])(.*?)\1''', caseSensitive: false),
      (m) {
        String style = m[2] ?? '';
        style = style.replaceAll('&quot;', "'");
        style = style.replaceAll(
          RegExp(r'''font-size\s*:[^;]*;?''', caseSensitive: false),
          '',
        );
        return 'style=${m[1]}$style${m[1]}';
      },
    );

    // 4. Strip empty paragraphs
    res = res.replaceAll(
      RegExp(
        r'<p[^>]*>(?:\s|&nbsp;|<(?:span|div|br)[^>]*>(?:\s|&nbsp;)*</(?:span|div)>|<br\s*/?>)*</p>',
        caseSensitive: false,
      ),
      '',
    );

    // ── PASS 0b: REMAP UNSUPPORTED LATEX COMMANDS ─────────────────────────
    res = res.replaceAllMapped(
      RegExp(r'\\operatorname\{([^}]*)\}'),
      (m) => '\\mathrm{${m[1]}}',
    );

    // ── PASS 1: BLOCK MATH ──────────────────────────────────────────────────

    res = res.replaceAllMapped(
      RegExp(r'\$\$(.*?)\$\$', dotAll: true),
      (m) => '<math-tex block="true">${m[1]}</math-tex>',
    );

    res = res.replaceAllMapped(
      RegExp(r'\\\[(.*?)\\\]', dotAll: true),
      (m) => '<math-tex block="true">${m[1]}</math-tex>',
    );

    // ── PASS 2: INLINE MATH ─────────────────────────────────────────────────

    res = res.replaceAllMapped(
      RegExp(r'\\\((.*?)\\\)', dotAll: true),
      (m) => '<math-tex>${m[1]}</math-tex>',
    );

    res = res.replaceAllMapped(
      RegExp(r'\$(?!\s)([^$\n]+?)(?<!\s)\$'),
      (m) => '<math-tex>${m[1]}</math-tex>',
    );

    // ── PASS 3: BARE DELIMITERS ─────────────────────────────────────────────

    final bareBracketRegex = RegExp(
      r'(?<!\[)\[([^\]]*?(?:\\|\^|_)[^\]]*?)\](?!\])',
    );
    final bareParenRegex = RegExp(
      r'(?<![a-zA-Z0-9])\(([^)]*?(?:\\|\^|_)[^)]*?)\)',
    );

    final tagPattern = RegExp(r'<math-tex[^>]*>[\s\S]*?</math-tex>');
    final buffer = StringBuffer();
    var cursor = 0;

    for (final match in tagPattern.allMatches(res)) {
      var before = res.substring(cursor, match.start);
      before = before.replaceAllMapped(
        bareBracketRegex,
        (m) => '<math-tex block="true">${m[1]!.trim()}</math-tex>',
      );
      before = before.replaceAllMapped(
        bareParenRegex,
        (m) => '<math-tex>${m[1]!.trim()}</math-tex>',
      );
      buffer.write(before);
      buffer.write(match.group(0));
      cursor = match.end;
    }

    var tail = res.substring(cursor);
    tail = tail.replaceAllMapped(
      bareBracketRegex,
      (m) => '<math-tex block="true">${m[1]!.trim()}</math-tex>',
    );
    tail = tail.replaceAllMapped(
      bareParenRegex,
      (m) => '<math-tex>${m[1]!.trim()}</math-tex>',
    );
    buffer.write(tail);

    res = buffer.toString();

    return res;
  }
}

class _MathWidgetFactory extends WidgetFactory {
  _MathWidgetFactory({
    required this.textColor,
    required this.fontSize,
    this.fontWeight,
    required this.maxWidth,
  });

  final Color textColor;
  final double fontSize;
  final FontWeight? fontWeight;
  final double maxWidth;

  @override
  void parse(BuildTree meta) {
    if (meta.element.localName == 'img') {
      final src = meta.element.attributes['src'];
      if (src != null &&
          (src.toLowerCase().contains('.svg') ||
              src.startsWith('data:image/svg+xml'))) {
        meta.register(
          BuildOp.inline(
            onRenderInlineBlock: (tree, child) {
              return _buildSvg(src);
            },
          ),
        );
        return;
      }

      super.parse(meta);

      // Reactively invert black-ink math/question images into crisp white text in Dark Mode,
      // and give all other images a tight light backing so transparent/dark-ink assets stay readable
      // (opaque images such as photos and diagrams are visually unaffected).
      meta.register(
        BuildOp.inline(
          onRenderInlineBlock: (tree, child) {
            if (_isEquationOrInlineImage(meta.element)) {
              return _DarkModeEquationFilter(child: child);
            }
            return _DarkModeImageBackground(child: child);
          },
        ),
      );
      return;
    }

    if (meta.element.localName == 'math-tex') {
      final isBlock = meta.element.attributes['block'] == 'true';

      final tex = meta.element.text.trim().replaceAll(RegExp(r'\s+'), ' ');

      // BLOCK EQUATIONS
      if (isBlock) {
        meta.register(
          BuildOp(
            onRenderBlock: (tree, placeholder) {
              return _buildBlockMath(tex);
            },
          ),
        );
      }
      // INLINE EQUATIONS
      else {
        meta.register(
          BuildOp.inline(
            onRenderInlineBlock: (tree, child) {
              final mathWidget = _buildInlineMath(tex);
              // Heuristic: If an inline equation is very long, it will overflow the line.
              // We wrap it in a scroll view constrained to the screen width.
              // Because it's an inline WidgetSpan, it will naturally wrap to the next
              // line if it doesn't fit next to the preceding text, preventing crashes.
              if (tex.length > 35) {
                return ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: mathWidget,
                  ),
                );
              }

              return Baseline(
                baseline: fontSize * 1.15,
                baselineType: TextBaseline.alphabetic,
                child: mathWidget,
              );
            },
          ),
        );
      }
    } else {
      super.parse(meta);
    }
  }

  Widget _buildInlineMath(String tex) {
    return Math.tex(
      tex,

      // Prevents giant display-style inline equations from breaking line height
      mathStyle: MathStyle.text,

      textStyle: TextStyle(
        color: textColor,
        fontSize: fontSize,
        fontWeight: fontWeight,
      ),

      onErrorFallback: (error) {
        return Text(
          tex,
          style: TextStyle(
            color: const Color(0xFFFF0000),
            fontSize: fontSize,
            fontWeight: fontWeight,
          ),
        );
      },
    );
  }

  static bool _isEquationOrInlineImage(dynamic element) {
    return _hasMathAttributes(element) ||
        _hasMathEngineUrl(element) ||
        _isLegacyInlineFormula(element);
  }

  static bool _hasMathAttributes(dynamic element) {
    final role = element.attributes['role']?.toLowerCase() ?? '';
    if (role == 'math') return true;

    final attrs = element.attributes;
    if (attrs.containsKey('data-mathml') || attrs.containsKey('data-latex')) {
      return true;
    }

    final className = element.attributes['class']?.toLowerCase() ?? '';
    if (className.isEmpty) return false;

    final classTokens = className.split(RegExp(r'\s+'));
    const exactMathClasses = {
      'wirisformula',
      'wirismark',
      'math',
      'formula',
      'equation',
      'latex',
      'math-tex',
    };

    // Matches WIRIS equation variants (e.g. Wirisformula, wirismark)
    return classTokens.any(
      (c) => exactMathClasses.contains(c) || c.startsWith('wiris'),
    );
  }

  static bool _hasMathEngineUrl(dynamic element) {
    final src = element.attributes['src']?.toLowerCase() ?? '';
    if (src.isEmpty) return false;

    const mathEngines = [
      'codecogs.com',
      'wiris.net',
      'wiris.com',
      'mimetex',
      'latex.php',
      '/wirisformula/',
    ];
    if (mathEngines.any(src.contains)) return true;

    return src.contains('?formula=') ||
        src.contains('&formula=') ||
        src.contains('?latex=') ||
        src.contains('&latex=');
  }

  // Narrow fallback for legacy inline formulas under /questions/ (<=50px, e.g. √2)
  // that lack math classes. Requires an inline align attribute so small untagged
  // figures/diagrams under /questions/ keep the light backing instead of inverting.
  static bool _isLegacyInlineFormula(dynamic element) {
    final height = _parseElementHeight(element);
    if (height == null || height > 50) return false;

    final src = element.attributes['src']?.toLowerCase() ?? '';
    if (src.isEmpty || !src.contains('/questions/')) return false;

    if (src.contains('emoji') ||
        src.contains('/icon') ||
        src.contains('avatar')) {
      return false;
    }

    final align = element.attributes['align']?.toLowerCase() ?? '';
    const inlineAligns = {'middle', 'absmiddle', 'baseline'};
    return inlineAligns.contains(align);
  }

  static double? _parseElementHeight(dynamic element) {
    final heightAttr = double.tryParse(
      element.attributes['height']?.trim() ?? '',
    );
    if (heightAttr != null && heightAttr > 0) return heightAttr;

    final style = element.attributes['style'] ?? '';
    final match = RegExp(
      r'height\s*:\s*([0-9.]+)\s*px',
      caseSensitive: false,
    ).firstMatch(style);
    return double.tryParse(match?.group(1) ?? '');
  }

  Widget _buildBlockMath(String tex) {
    final mathWidget = Math.tex(
      tex,

      mathStyle: MathStyle.display,

      textStyle: TextStyle(
        color: textColor,
        fontSize: fontSize,
        fontWeight: fontWeight,
      ),

      onErrorFallback: (error) {
        return Text(
          tex,
          style: TextStyle(
            color: const Color(0xFFFF0000),
            fontSize: fontSize,
            fontWeight: fontWeight,
          ),
        );
      },
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Center(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: mathWidget,
        ),
      ),
    );
  }

  Widget _buildSvg(String src) {
    try {
      if (src.startsWith('data:image/svg+xml;base64,')) {
        final raw = src.substring('data:image/svg+xml;base64,'.length);
        return SvgPicture.memory(
          base64Decode(raw),
          placeholderBuilder: (_) => const SizedBox.shrink(),
        );
      } else if (src.startsWith('data:image/svg+xml;utf8,') ||
          src.startsWith('data:image/svg+xml,')) {
        final prefix = src.startsWith('data:image/svg+xml;utf8,')
            ? 'data:image/svg+xml;utf8,'
            : 'data:image/svg+xml,';
        final raw = Uri.decodeComponent(src.substring(prefix.length));
        return SvgPicture.string(
          raw,
          placeholderBuilder: (_) => const SizedBox.shrink(),
        );
      } else {
        String fullUrl = src;
        if (!src.startsWith('http://') && !src.startsWith('https://')) {
          final base = AppConfig.apiBaseUrl.endsWith('/')
              ? AppConfig.apiBaseUrl.substring(
                  0,
                  AppConfig.apiBaseUrl.length - 1,
                )
              : AppConfig.apiBaseUrl;
          final path = src.startsWith('/') ? src : '/$src';
          fullUrl = '$base$path';
        }
        return SvgPicture.network(
          fullUrl,
          placeholderBuilder: (_) => const SizedBox.shrink(),
        );
      }
    } catch (_) {
      return const SizedBox.shrink();
    }
  }
}

class _DarkModeImageBackground extends StatelessWidget {
  const _DarkModeImageBackground({required this.child});

  static const Color _lightImageBackdrop = Color(0xFFFFFFFF);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Design.of(context).isDark;
    if (!isDark) {
      return child;
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1.0,
      heightFactor: 1.0,
      child: ColoredBox(color: _lightImageBackdrop, child: child),
    );
  }
}

class _DarkModeEquationFilter extends StatelessWidget {
  const _DarkModeEquationFilter({required this.child});

  final Widget child;

  static const ColorFilter _invertFilter = ColorFilter.matrix([
    -1, 0, 0, 0, 255, // R
    0, -1, 0, 0, 255, // G
    0, 0, -1, 0, 255, // B
    0, 0, 0, 1, 0, // A
  ]);

  @override
  Widget build(BuildContext context) {
    final isDark = Design.of(context).isDark;
    if (!isDark) {
      return child;
    }
    return ColorFiltered(colorFilter: _invertFilter, child: child);
  }
}

class _ZoomableImageViewer extends StatelessWidget {
  const _ZoomableImageViewer({required this.imageUrl, required this.design});

  final String imageUrl;
  final DesignConfig design;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        color: design.colors.transparent, // Transparent to catch tap
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 5.0,
                    child: Builder(
                      builder: (context) {
                        if (imageUrl.startsWith('data:image')) {
                          try {
                            // Extract just the base64 part
                            final commaIndex = imageUrl.indexOf(',');
                            if (commaIndex != -1) {
                              // We use dart:convert if we imported it, but for data URIs UriData works:
                              final uriData = UriData.parse(imageUrl);
                              return Image.memory(
                                uriData.contentAsBytes(),
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return _buildErrorText(design);
                                },
                              );
                            }
                          } catch (e) {
                            return _buildErrorText(design);
                          }
                        }

                        if (imageUrl.startsWith('file://')) {
                          final path = imageUrl.replaceFirst('file://', '');
                          return Image.file(
                            File(path),
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return _buildErrorText(design);
                            },
                          );
                        }

                        return Image.network(
                          imageUrl,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Center(
                              child: AppLoadingIndicator(
                                color: design.colors.primary.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return _buildErrorText(design);
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 24,
              right: 24,
              child: SafeArea(
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: design.colors.onPrimary.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      LucideIcons.x,
                      color: design.colors.onPrimary,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorText(DesignConfig design) {
    return Center(
      child: Text(
        'Failed to load image',
        style: TextStyle(
          color: design.colors.textInverse,
          fontSize: 14,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }
}
