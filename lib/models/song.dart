class Song {
  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.keyName,
    required this.category,
    this.youtubeUrl,
    this.active,
    this.categoryId,
    this.createdBy,
    this.content,
  });

  final String id;
  final String title;
  final String artist;
  final String keyName;
  final String category;

  final String? youtubeUrl;
  final bool? active;
  final int? categoryId;
  final String? createdBy;
  final String? content;

  factory Song.fromJson(Map<String, dynamic> json) {
    final category = json['category'];
    final user = json['user'];

    return Song(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      artist: (json['artist'] ?? '').toString(),
      keyName: (json['key'] ?? json['keyName'] ?? '').toString(),
      youtubeUrl: (json['url_song'] ?? json['youtubeUrl'])?.toString(),
      active: json['active'] is bool ? json['active'] as bool : null,
      categoryId: json['categoryId'] is int ? json['categoryId'] as int : null,
      category: category is Map
          ? (category['name'] ?? '').toString()
          : (json['category'] ?? json['categoryName'] ?? '').toString(),
      createdBy: user is Map ? (user['name'] ?? '').toString() : null,
      content: json['content']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'key': keyName,
      'url_song': youtubeUrl,
      'active': active,
      'categoryId': categoryId,
      'category': {'name': category},
      'user': createdBy == null ? null : {'name': createdBy},
      'content': content,
    };
  }
}
