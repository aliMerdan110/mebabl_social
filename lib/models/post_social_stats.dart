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
      postId: json['postId'] as String,
      likes: (json['likes'] as num?)?.toInt() ?? 0,
      comments: (json['comments'] as num?)?.toInt() ?? 0,
      shares: (json['shares'] as num?)?.toInt() ?? 0,
      reposts: (json['reposts'] as num?)?.toInt() ?? 0,
      liked: json['liked'] as bool? ?? false,
      reposted: json['reposted'] as bool? ?? false,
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
