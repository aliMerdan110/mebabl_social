/// Visibility values accepted by the Babilo Content API.
abstract final class SocialPostVisibility {
  static const String public = 'Public';
  static const String followers = 'Followers';
  static const String private = 'Private';

  static const List<String> values = [public, followers, private];
}

/// Post projection returned by Social feeds and Content post endpoints.
class SocialPost {
  final String id;
  final String ownerAccountId;
  final String? text;
  final DateTime createdAt;
  final String visibility;
  final List<SocialPostAttachment> attachments;
  final String? authorUsername;
  final String? authorDisplayName;
  final String? authorPhotoUrl;

  const SocialPost({
    required this.id,
    required this.ownerAccountId,
    required this.createdAt,
    required this.visibility,
    required this.attachments,
    this.text,
    this.authorUsername,
    this.authorDisplayName,
    this.authorPhotoUrl,
  });

  @Deprecated('Use ownerAccountId; post ownership is Account-scoped.')
  String get ownerId => ownerAccountId;

  factory SocialPost.fromJson(Map<String, dynamic> json) {
    final rawAttachments = json['attachments'] ?? json['Attachments'];
    if (rawAttachments != null && rawAttachments is! List) {
      throw const FormatException('Expected "attachments" to be an array.');
    }

    return SocialPost(
      id: _requiredString(json, 'id'),
      ownerAccountId: _requiredStringEither(json, 'ownerAccountId', 'ownerId'),
      text: _optionalString(json, 'text'),
      createdAt: _requiredDateTime(json, 'createdAt'),
      visibility: _requiredString(json, 'visibility'),
      authorUsername: _optionalString(json, 'authorUsername'),
      authorDisplayName: _optionalString(json, 'authorDisplayName'),
      authorPhotoUrl: _optionalString(json, 'authorPhotoUrl'),
      attachments: (rawAttachments as List<dynamic>? ?? const [])
          .map(
            (item) => SocialPostAttachment.fromJson(_asMap(item, 'attachment')),
          )
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'ownerAccountId': ownerAccountId,
    'text': text,
    'createdAt': createdAt.toIso8601String(),
    'visibility': visibility,
    'authorUsername': authorUsername,
    'authorDisplayName': authorDisplayName,
    'authorPhotoUrl': authorPhotoUrl,
    'attachments': attachments.map((item) => item.toJson()).toList(),
  };
}

/// A post attachment is a reference to a Project-wide MediaAsset.
///
/// `mediaAssetId` is nullable only for historical server records that have not
/// yet been migrated. The SDK never exposes or resolves legacy file identifiers,
/// storage paths, or server-provided attachment URLs.
class SocialPostAttachment {
  final String id;
  final String type;
  final int order;
  final String name;
  final String? contentType;
  final int size;
  final bool isPublic;
  final DateTime createdAt;
  final String? mediaAssetId;

  const SocialPostAttachment({
    required this.id,
    required this.type,
    required this.order,
    required this.name,
    required this.size,
    required this.isPublic,
    required this.createdAt,
    this.contentType,
    this.mediaAssetId,
  });

  bool get isProjectMedia {
    final value = mediaAssetId;
    return value != null && value.trim().isNotEmpty;
  }

  factory SocialPostAttachment.fromJson(Map<String, dynamic> json) {
    return SocialPostAttachment(
      id: _requiredString(json, 'id'),
      type: _requiredString(json, 'type'),
      order: _integer(json, 'order'),
      name: _requiredString(json, 'name'),
      contentType: _optionalString(json, 'contentType'),
      size: _integer(json, 'size'),
      isPublic: _boolean(json, 'isPublic'),
      createdAt: _requiredDateTime(json, 'createdAt'),
      mediaAssetId: _optionalString(json, 'mediaAssetId'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'order': order,
    'name': name,
    'contentType': contentType,
    'size': size,
    'isPublic': isPublic,
    'createdAt': createdAt.toIso8601String(),
    'mediaAssetId': mediaAssetId,
  };
}

Map<String, dynamic> _asMap(dynamic value, String name) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return value.cast<String, dynamic>();
  throw FormatException('Expected $name to be a JSON object.');
}

Object? _value(Map<String, dynamic> json, String key) =>
    json[key] ?? json['${key[0].toUpperCase()}${key.substring(1)}'];

String _requiredString(Map<String, dynamic> json, String key) {
  final value = _value(json, key);
  if (value is String) return value;
  throw FormatException('Expected "$key" to be a string.');
}

String? _optionalString(Map<String, dynamic> json, String key) {
  final value = _value(json, key);
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('Expected "$key" to be a string or null.');
}

int _integer(Map<String, dynamic> json, String key) {
  final value = _value(json, key);
  if (value is num) return value.toInt();
  throw FormatException('Expected "$key" to be a number.');
}

bool _boolean(Map<String, dynamic> json, String key) {
  final value = _value(json, key);
  if (value is bool) return value;
  throw FormatException('Expected "$key" to be a boolean.');
}

DateTime _requiredDateTime(Map<String, dynamic> json, String key) {
  final value = _value(json, key);
  if (value is String) return DateTime.parse(value);
  throw FormatException('Expected "$key" to be an ISO-8601 string.');
}

String _requiredStringEither(
  Map<String, dynamic> json,
  String canonicalKey,
  String legacyKey,
) {
  final value = json[canonicalKey] ?? json[legacyKey];
  if (value is String) return value;
  throw FormatException('Expected "$canonicalKey" to be a string.');
}
