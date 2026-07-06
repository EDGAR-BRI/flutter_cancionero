import 'package:flutter/material.dart';

import '../../models/song.dart';
import 'song_tile.dart';

class SongGrid extends StatelessWidget {
  const SongGrid({super.key, required this.songs});

  final List<Song> songs;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 1000
            ? 3
            : width >= 650
            ? 2
            : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: songs.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 140,
          ),
          itemBuilder: (context, index) => SongTile(song: songs[index]),
        );
      },
    );
  }
}
