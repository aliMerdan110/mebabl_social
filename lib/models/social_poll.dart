/// A poll option. Counts and percentages are null while the backend hides
/// results until the current viewer has voted (except for the post owner).
class SocialPollOption {
  final String id;
  final String text;
  final int displayOrder;
  final int? voteCount;
  final double? percentage;
  final bool isSelected;

  const SocialPollOption({
    required this.id,
    required this.text,
    required this.displayOrder,
    required this.isSelected,
    this.voteCount,
    this.percentage,
  });

  factory SocialPollOption.fromJson(Map<String, dynamic> json) => SocialPollOption(
        id: _requiredString(json, 'id'),
        text: _requiredString(json, 'text'),
        displayOrder: _integer(json, 'displayOrder'),
        voteCount: _optionalInteger(json, 'voteCount'),
        percentage: _optionalDouble(json, 'percentage'),
        isSelected: _boolean(json, 'isSelected'),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'displayOrder': displayOrder,
        'voteCount': voteCount,
        'percentage': percentage,
        'isSelected': isSelected,
      };
}

/// Poll response returned by create, get and vote endpoints.
///
/// The backend never includes voter identities. `canVote` and `hasVoted` are
/// viewer-specific; nullable totals indicate that results are still hidden.
class SocialPoll {
  final String id;
  final String postId;
  final String question;
  final bool allowsMultipleChoices;
  final bool allowVoteChanges;
  final bool hideResultsUntilVoted;
  final bool isClosed;
  final DateTime? closesAtUtc;
  final DateTime createdAt;
  final int? totalVotes;
  final bool hasVoted;
  final bool canVote;
  final List<SocialPollOption> options;

  const SocialPoll({
    required this.id,
    required this.postId,
    required this.question,
    required this.allowsMultipleChoices,
    required this.allowVoteChanges,
    required this.hideResultsUntilVoted,
    required this.isClosed,
    required this.createdAt,
    required this.hasVoted,
    required this.canVote,
    required this.options,
    this.closesAtUtc,
    this.totalVotes,
  });

  factory SocialPoll.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    if (rawOptions is! List) {
      throw const FormatException('Expected "options" to be an array.');
    }

    return SocialPoll(
      id: _requiredString(json, 'id'),
      postId: _requiredString(json, 'postId'),
      question: _requiredString(json, 'question'),
      allowsMultipleChoices: _boolean(json, 'allowsMultipleChoices'),
      allowVoteChanges: _boolean(json, 'allowVoteChanges'),
      hideResultsUntilVoted: _boolean(json, 'hideResultsUntilVoted'),
      isClosed: _boolean(json, 'isClosed'),
      closesAtUtc: _optionalDateTime(json, 'closesAtUtc'),
      createdAt: _requiredDateTime(json, 'createdAt'),
      totalVotes: _optionalInteger(json, 'totalVotes'),
      hasVoted: _boolean(json, 'hasVoted'),
      canVote: _boolean(json, 'canVote'),
      options: rawOptions
          .map((item) => SocialPollOption.fromJson(_asMap(item)))
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'postId': postId,
        'question': question,
        'allowsMultipleChoices': allowsMultipleChoices,
        'allowVoteChanges': allowVoteChanges,
        'hideResultsUntilVoted': hideResultsUntilVoted,
        'isClosed': isClosed,
        'closesAtUtc': closesAtUtc?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'totalVotes': totalVotes,
        'hasVoted': hasVoted,
        'canVote': canVote,
        'options': options.map((item) => item.toJson()).toList(),
      };
}

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return value.cast<String, dynamic>();
  throw const FormatException('Expected a poll option JSON object.');
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('Expected "$key" to be a string.');
}

int _integer(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) return value.toInt();
  throw FormatException('Expected "$key" to be a number.');
}

int? _optionalInteger(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is num) return value.toInt();
  throw FormatException('Expected "$key" to be a number or null.');
}

double? _optionalDouble(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is num) return value.toDouble();
  throw FormatException('Expected "$key" to be a number or null.');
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

DateTime? _optionalDateTime(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is String) return DateTime.parse(value);
  throw FormatException('Expected "$key" to be an ISO-8601 string or null.');
}
