import 'song.dart';

class Misa {
  const Misa({
    required this.id,
    required this.title,
    required this.dateMisa,
    required this.visibility,
    required this.songs,
    this.isOwner,
    this.createdBy,
  });

  final String id;
  final String title;
  final DateTime dateMisa;
  final String visibility;
  final List<MisaSongItem> songs;
  final bool? isOwner;
  final String? createdBy;

  int get songsCount => songs.length;

  factory Misa.fromJson(Map<String, dynamic> json) {
    final misaSongs = json['misaSongs'];
    final user = json['user'];

    return Misa(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      dateMisa:
          DateTime.tryParse((json['dateMisa'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      visibility: (json['visibility'] ?? 'PUBLIC').toString(),
      songs: misaSongs is List
          ? misaSongs
                .whereType<Map>()
                .map((e) => MisaSongItem.fromJson(e.cast<String, dynamic>()))
                .toList(growable: false)
          : const <MisaSongItem>[],
      isOwner: json['isOwner'] is bool ? json['isOwner'] as bool : null,
      createdBy: user is Map ? (user['name'] ?? '').toString() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'dateMisa': dateMisa.toIso8601String(),
      'visibility': visibility,
      'misaSongs': songs.map((e) => e.toJson()).toList(growable: false),
      'isOwner': isOwner,
      'user': createdBy == null ? null : {'name': createdBy},
    };
  }
}

class MisaSongItem {
  const MisaSongItem({
    required this.id,
    required this.song,
    this.momentName,
    this.keyOverride,
  });

  final String id;
  final Song song;
  final String? momentName;
  final String? keyOverride;

  factory MisaSongItem.fromJson(Map<String, dynamic> json) {
    final moment = json['moment'];
    return MisaSongItem(
      id: (json['id'] ?? '').toString(),
      song: json['song'] is Map
          ? Song.fromJson((json['song'] as Map).cast<String, dynamic>())
          : const Song(
              id: '',
              title: '',
              artist: '',
              keyName: '',
              category: '',
            ),
      momentName: moment is Map ? (moment['nombre'] ?? '').toString() : null,
      keyOverride: json['key']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'song': song.toJson(),
      'moment': momentName == null ? null : {'nombre': momentName},
      'key': keyOverride,
    };
  }
}
