/// Summary item returned by `POST /mobileapi/announcements`.
class BPElearnAnnouncementItemDto {
  final String id;
  final String subject;
  final String createdAt;
  final bool read;

  const BPElearnAnnouncementItemDto({
    required this.id,
    required this.subject,
    required this.createdAt,
    required this.read,
  });

  factory BPElearnAnnouncementItemDto.fromJson(Map<String, dynamic> json) {
    return BPElearnAnnouncementItemDto(
      id: json['id']?.toString() ?? '',
      subject: json['subject']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      read: json['read'] == true,
    );
  }
}

/// Paginated list payload returned by `POST /mobileapi/announcements`.
class BPElearnAnnouncementListResponseDto {
  final List<BPElearnAnnouncementItemDto> data;
  final int total;
  final int unread;
  final int days;
  final int page;
  final int pages;
  final int length;
  final int from;
  final int to;

  const BPElearnAnnouncementListResponseDto({
    this.data = const [],
    this.total = 0,
    this.unread = 0,
    this.days = 90,
    this.page = 1,
    this.pages = 0,
    this.length = 10,
    this.from = 0,
    this.to = 0,
  });

  factory BPElearnAnnouncementListResponseDto.fromJson(
    Map<String, dynamic> json,
  ) {
    final payload = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final rawList = payload['data'] as List?;
    final items = rawList == null
        ? const <BPElearnAnnouncementItemDto>[]
        : rawList
              .whereType<Map>()
              .map(
                (item) => BPElearnAnnouncementItemDto.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList();

    return BPElearnAnnouncementListResponseDto(
      data: items,
      total: _parseInt(payload['total']),
      unread: _parseInt(payload['unread']),
      days: _parseInt(payload['days'], fallback: 90),
      page: _parseInt(payload['page'], fallback: 1),
      pages: _parseInt(payload['pages']),
      length: _parseInt(payload['length'], fallback: 10),
      from: _parseInt(payload['from']),
      to: _parseInt(payload['to']),
    );
  }
}

/// Full announcement payload returned by `POST /mobileapi/announcement`.
class BPElearnAnnouncementDetailDto {
  final String id;
  final String subject;
  final String createdAt;
  final bool read;
  final String message;

  const BPElearnAnnouncementDetailDto({
    required this.id,
    required this.subject,
    required this.createdAt,
    required this.read,
    required this.message,
  });

  factory BPElearnAnnouncementDetailDto.fromJson(Map<String, dynamic> json) {
    final payload = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return BPElearnAnnouncementDetailDto(
      id: payload['id']?.toString() ?? '',
      subject: payload['subject']?.toString() ?? '',
      createdAt: payload['created_at']?.toString() ?? '',
      read: payload['read'] == true,
      message: payload['message']?.toString() ?? '',
    );
  }

  /// Plain-text representation of [message] with HTML stripped and URLs kept
  /// strictly non-clickable.
  String get plainTextMessage => erpAnnouncementHtmlToPlainText(message);
}

int _parseInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

/// Converts an ERP announcement HTML body into readable plain text so URLs and
/// links render as non-clickable text rather than interactive hyperlinks.
String erpAnnouncementHtmlToPlainText(String html) {
  if (html.trim().isEmpty) return '';

  var text = html.replaceAll('\r\n', '\n').replaceAll('\r', '\n');

  // Remove non-visual blocks first.
  text = text.replaceAll(
    RegExp(r'<(script|style)\b[^>]*>[\s\S]*?</\1>', caseSensitive: false),
    '',
  );

  // Preserve anchor URL text when link text hides the target URL.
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
        if (label.isEmpty) return href;
        if (label.contains(href)) return label;
        return '$label ($href)';
      }
      return label;
    },
  );

  // Convert structural HTML breaks into newlines before stripping remaining tags.
  text = text
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<li\b[^>]*>', caseSensitive: false), '\n• ')
      .replaceAll(
        RegExp(r'</(p|div|li|tr|h[1-6]|blockquote)>', caseSensitive: false),
        '\n',
      )
      .replaceAll(RegExp(r'<[^>]+>'), '');

  text = _decodeHtmlEntities(text);

  final lines = text
      .split('\n')
      .map((line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
      .toList();

  return lines.join('\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}

String _decodeHtmlEntities(String input) {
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
