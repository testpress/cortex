import '../../utils/html_to_plain_text.dart';

/// Summary item returned by `GET /api/v3/student-announcements/`.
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

/// Full announcement payload returned by `GET /api/v3/student-announcements/{id}/`.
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
    return AnnouncementDetail(
      id: json['id']?.toString() ?? '',
      subject: json['subject']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      read: json['read'] == true,
      message: json['message']?.toString() ?? '',
    );
  }

  /// Plain-text representation of [message] with non-clickable URLs.
  String get plainTextMessage => HtmlToPlainText.convert(message);
}
