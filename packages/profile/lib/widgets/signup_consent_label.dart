import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:html/dom.dart' as html;
import 'package:html/parser.dart' show parseFragment;

/// Renders consent markup as text and links. Embedded content and scripts are ignored.
class SignupConsentLabel extends StatefulWidget {
  const SignupConsentLabel({
    super.key,
    required this.markup,
    required this.requiredField,
  });

  final String markup;
  final bool requiredField;

  @override
  State<SignupConsentLabel> createState() => _SignupConsentLabelState();
}

class _SignupConsentLabelState extends State<SignupConsentLabel> {
  final _links = <Uri, TapGestureRecognizer>{};

  @override
  void dispose() {
    for (final recognizer in _links.values) {
      recognizer.dispose();
    }
    super.dispose();
  }

  Future<void> _openLink(Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Show the same feedback for missing and failing browser handlers.
    }
    if (mounted) {
      AppToast.show(
        context,
        message: L10n.of(context).couldNotOpenLink,
        isError: true,
      );
    }
  }

  Iterable<InlineSpan> _spans(Iterable<html.Node> nodes, Color color) sync* {
    for (final node in nodes) {
      if (node is html.Text) {
        yield TextSpan(text: node.text.replaceAll(RegExp(r'\s+'), ' '));
      } else if (node is html.Element) {
        switch (node.localName) {
          case 'script' || 'style' || 'iframe' || 'object':
            continue;
          case 'br':
            yield const TextSpan(text: '\n');
          case 'a':
            final href = node.attributes['href']?.trim();
            final link = href == null || href.isEmpty
                ? null
                : Uri.tryParse(href);
            final uri = link == null
                ? null
                : Uri.tryParse(AppConfig.apiBaseUrl)?.resolveUri(link);
            if (uri != null &&
                (uri.scheme == 'https' || uri.scheme == 'http') &&
                uri.host.isNotEmpty &&
                uri.userInfo.isEmpty) {
              yield TextSpan(
                text: node.text,
                style: TextStyle(
                  color: color,
                  decoration: TextDecoration.underline,
                ),
                recognizer: _links.putIfAbsent(
                  uri,
                  () => TapGestureRecognizer()..onTap = () => _openLink(uri),
                ),
              );
            } else {
              yield* _spans(node.nodes, color);
            }
          default:
            yield* _spans(node.nodes, color);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return Text.rich(
      TextSpan(
        children: [
          ..._spans(parseFragment(widget.markup).nodes, design.colors.primary),
          if (widget.requiredField) const TextSpan(text: ' *'),
        ],
      ),
      style: design.typography.body.copyWith(color: design.colors.textPrimary),
    );
  }
}
