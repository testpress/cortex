import 'dart:convert';
import 'dart:math';

/// The local HTML wrapper and exit nonce for one Fermion live WebView.
class FermionEmbedHtml {
  const FermionEmbedHtml._(this._embedUri, this.baseUrl, this.exitNonce);

  static const stageExitChannel = 'FermionStageExit';

  final Uri _embedUri;
  final String baseUrl;
  final String exitNonce;

  static FermionEmbedHtml? fromUrl(String url, {required String instituteUrl}) {
    final embedUri = Uri.tryParse(url);
    if (embedUri == null ||
        embedUri.scheme != 'https' ||
        embedUri.host.isEmpty) {
      return null;
    }

    final institute = Uri.tryParse(instituteUrl);
    final baseUrl = institute != null &&
            institute.scheme == 'https' &&
            institute.host.isNotEmpty &&
            institute.origin != embedUri.origin
        ? '${institute.origin}/'
        : 'https://fermion-wrapper.invalid/';
    final random = Random.secure();
    final nonce =
        base64UrlEncode(List.generate(16, (_) => random.nextInt(256)));
    return FermionEmbedHtml._(embedUri, baseUrl, nonce);
  }

  String get html {
    final escape = const HtmlEscape(HtmlEscapeMode.attribute);
    return '''
<!doctype html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <style>
    html, body { margin: 0; width: 100%; height: 100%; overflow: hidden; }
    iframe { display: block; width: 100%; height: 100%; border: 0; }
  </style>
</head>
<body>
  <!-- Fermion requires scripts to run and its own origin for media permissions
       and verified stage-exit messages. The wrapper uses a separate origin. -->
  <iframe id="fermion" title="Fermion"
    data-src="${escape.convert(_embedUri.toString())}"
    data-origin="${escape.convert(_embedUri.origin)}"
    sandbox="allow-scripts allow-same-origin allow-forms allow-downloads allow-presentation"
    allow="camera; microphone; display-capture; encrypted-media; autoplay; fullscreen; picture-in-picture"
    allowfullscreen></iframe>
  <script>
    const frame = document.getElementById('fermion');
    window.addEventListener('message', (event) => {
      if (event.source === frame.contentWindow &&
          event.origin === frame.dataset.origin &&
          event.data?.type === 'webrtc:left-stage') {
        frame.remove();
        window.$stageExitChannel.postMessage('$exitNonce');
      }
    });
    frame.src = frame.dataset.src;
  </script>
</body>
</html>
''';
  }
}
