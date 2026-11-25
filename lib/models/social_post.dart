/// Values returned by `PostDto.Visibility`.
abstract final class SocialPostVisibility {
  static const String public = 'Public';
  static const String followers = 'Followers';
  static const String private = 'Private';
}

/// Post projection returned by Social feed, bookmarks and hashtag endpoints.
///
/// This is intentionally separate from `mebabl_content.Post`: the Social API
/// also returns the post visibility value and uses its own attachment DTO.
class SocialPost {
  final String id;
  final String ownerId;
  final String? text;
  final DateTime createdAt;
  final String visibility;
  final List<SocialPostAttachment> attachments;
  final String? authorUsername;
  final String? authorDisplayName;
  final String? authorPhotoUrl;

  const SocialPost({
    required this.id,
    required this.ownerId,
    required this.createdAt,
    required this.visibility,
    required this.attachments,
    this.text,
    this.authorUsername,
    this.authorDisplayName,
    this.authorPhotoUrl,
  });

  factory SocialPost.fromJson(Map<String, dynamic> json) {
    final rawAttachments = json['attachments'];
    if (rawAttachments != null && rawAttachments is! List) {
      throw const FormatException('Expected "attachments" to be an array.');
    }

    return SocialPost(
      id: _requiredString(json, 'id'),
      ownerId: _requiredString(json, 'ownerId'),
      text: _optionalString(json, 'text'),
      createdAt: _requiredDateTime(json, 'createdAt'),
      visibility: _requiredString(json, 'visibility'),
      authorUsername: _optionalString(json, 'authorUsername'),
      authorDisplayName: _optionalString(json, 'authorDisplayName'),
      authorPhotoUrl: _optionalString(json, 'authorPhotoUrl'),
      attachments: (rawAttachments as List<dynamic>? ?? const [])
          .map((item) => SocialPostAttachment.fromJson(_asMap(item, 'attachment')))
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'ownerId': ownerId,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
        'visibility': visibility,
        'authorUsername': authorUsername,
        'authorDisplayName': authorDisplayName,
        'authorPhotoUrl': authorPhotoUrl,
        'attachments': attachments.map((item) => item.toJson()).toList(),
      };
}

/// Attachment shape returned by `PostAttachmentDto` in the Social API.
class SocialPostAttachment {
  final String id;
  final String? storageFileId;
  final String type;
  final int order;
  final String name;
  final String path;
  final String? contentType;
  final int size;
  final bool isPublic;
  final DateTime createdAt;
  final String url;
  final String? mediaAssetId;

  const SocialPostAttachment({
    required this.id,
    required this.type,
    required this.order,
    required this.name,
    required this.path,
    required this.size,
    required this.isPublic,
    required this.createdAt,
    required this.url,
    this.storageFileId,
    this.contentType,
    this.mediaAssetId,
  });

  factory SocialPostAttachment.fromJson(Map<String, dynamic> json) {
    return SocialPostAttachment(
      id: _requiredString(json, 'id'),
      storageFileId: _optionalString(json, 'storageFileId'),
      type: _requiredString(json, 'type'),
      order: _integer(json, 'order'),
      name: _requiredString(json, 'name'),
      path: _requiredString(json, 'path'),
      contentType: _optionalString(json, 'contentType'),
      size: _integer(json, 'size'),
      isPublic: _boolean(json, 'isPublic'),
      createdAt: _requiredDateTime(json, 'createdAt'),
      url: _requiredString(json, 'url'),
      mediaAssetId: _optionalString(json, 'mediaAssetId'),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'storageFileId': storageFileId,
        'type': type,
        'order': order,
        'name': name,
        'path': path,
        'contentType': contentType,
        'size': size,
        'isPublic': isPublic,
        'createdAt': createdAt.toIso8601String(),
        'url': url,
        'mediaAssetId': mediaAssetId,
      };
}

Map<String, dynamic> _asMap(dynamic value, String name) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return value.cast<String, dynamic>();
  throw FormatException('Expected $name to be a JSON object.');
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('Expected "$key" to be a string.');
}

String? _optionalString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('Expected "$key" to be a string or null.');
}

int _integer(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) return value.toInt();
  throw FormatException('Expected "$key" to be a number.');
}

bool _boolean(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is bool) return value;
  throw FormatException('Expected "$key" to be a boolean.');
}

DateTime _requiredDateTime(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return DateTime.parse(value);
  throw FormatException('Expected "$key" to be an ISO-8601 string.');
}
