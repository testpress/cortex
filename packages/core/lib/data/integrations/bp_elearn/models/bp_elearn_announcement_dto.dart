import '../../../../utils/html_to_plain_text.dart';

/// Summary item returned by `POST /mobileapi/announcements`.
class AnnouncementSummary {
  final String id;
  final String subject;
  final String createdAt;
  final bool read;

  const AnnouncementSummary({
    required this.id,
    required this.subject,
    required this.createdAt,
    required this.read,
  });

  factory AnnouncementSummary.fromJson(Map<String, dynamic> json) {
    return AnnouncementSummary(
      id: json['id']?.toString() ?? '',
      subject: json['subject']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      read: json['read'] == true,
    );
  }
}

/// Paginated list payload returned by `POST /mobileapi/announcements`.
class AnnouncementPage {
  final List<AnnouncementSummary> items;
  final int total;
  final int unread;
  final int page;
  final int pages;
  final int length;
  final int from;
  final int to;

  const AnnouncementPage({
    this.items = const [],
    this.total = 0,
    this.unread = 0,
    this.page = 1,
    this.pages = 0,
    this.length = 10,
    this.from = 0,
    this.to = 0,
  });

  factory AnnouncementPage.fromJson(Map<String, dynamic> json) {
    final payload = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final rawList = payload['data'] as List?;
    final items = rawList == null
        ? const <AnnouncementSummary>[]
        : rawList
              .whereType<Map>()
              .map(
                (item) => AnnouncementSummary.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList();

    return AnnouncementPage(
      items: items,
      total: _parseInt(payload['total']),
      unread: _parseInt(payload['unread']),
      page: _parseInt(payload['page'], fallback: 1),
      pages: _parseInt(payload['pages']),
      length: _parseInt(payload['length'], fallback: 10),
      from: _parseInt(payload['from']),
      to: _parseInt(payload['to']),
    );
  }
}

/// Full announcement payload returned by `POST /mobileapi/announcement`.
class AnnouncementDetail {
  final String id;
  final String subject;
  final String createdAt;
  final bool read;
  final String message;

  const AnnouncementDetail({
    required this.id,
    required this.subject,
    required this.createdAt,
    required this.read,
    required this.message,
  });

  factory AnnouncementDetail.fromJson(Map<String, dynamic> json) {
    final payload = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return AnnouncementDetail(
      id: payload['id']?.toString() ?? '',
      subject: payload['subject']?.toString() ?? '',
      createdAt: payload['created_at']?.toString() ?? '',
      read: payload['read'] == true,
      message: payload['message']?.toString() ?? '',
    );
  }

  /// Plain-text representation of [message] with non-clickable URLs.
  String get plainTextMessage => HtmlToPlainText.convert(message);
}

int _parseInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}
