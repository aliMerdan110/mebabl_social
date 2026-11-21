/// Aggregated social counters and the current user's post state.
class PostSocialStats {
  final String postId;
  final int likes;
  final int comments;
  final int shares;
  final int reposts;
  final bool liked;
  final bool reposted;

  const PostSocialStats({
    required this.postId,
    required this.likes,
    required this.comments,
    required this.shares,
    required this.reposts,
    required this.liked,
    required this.reposted,
  });

  factory PostSocialStats.fromJson(Map<String, dynamic> json) {
    return PostSocialStats(
      postId: _requiredString(json, 'postId'),
      likes: _integer(json, 'likes'),
      comments: _integer(json, 'comments'),
      shares: _integer(json, 'shares'),
      reposts: _integer(json, 'reposts'),
      liked: _boolean(json, 'liked'),
      reposted: _boolean(json, 'reposted'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'postId': postId,
      'likes': likes,
      'comments': comments,
      'shares': shares,
      'reposts': reposts,
      'liked': liked,
      'reposted': reposted,
    };
  }
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('Expected "$key" to be a string.');
}

int _integer(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return 0;
  if (value is num) return value.toInt();
  throw FormatException('Expected "$key" to be a number.');
}

bool _boolean(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return false;
  if (value is bool) return value;
  throw FormatException('Expected "$key" to be a boolean.');
}
