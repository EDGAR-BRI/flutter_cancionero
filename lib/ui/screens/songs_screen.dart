import 'package:flutter/material.dart';

import '../../models/song.dart';
import '../../theme/app_colors.dart';
import '../widgets/category_chips.dart';
import '../widgets/song_grid.dart';

class SongsScreen extends StatelessWidget {
  const SongsScreen({super.key, required this.searchQuery});

  final String searchQuery;

  @override
  Widget build(BuildContext context) {
    final title = searchQuery.isEmpty
        ? 'Todas las canciones'
        : 'Resultados para: "$searchQuery"';
    final songs = _mockSongs
        .where(
          (s) => searchQuery.isEmpty ||
              s.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
              s.artist.toLowerCase().contains(searchQuery.toLowerCase()),
        )
        .toList(growable: false);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.accentMain,
                    ),
              ),
              const SizedBox(height: 16),
              const CategoryChips(
                categories: [
                  'Explorar Todas',
                  'Entrada',
                  'Comunión',
                  'Salida',
                  'María',
                ],
              ),
              const SizedBox(height: 8),
              SongGrid(songs: songs),
            ],
          ),
        ),
      ),
    );
  }
}

const _mockSongs = <Song>[
  Song(
    id: '1',
    title: 'Santo es el Señor',
    artist: 'Ministerio',
    keyName: 'G',
    category: 'Misa',
  ),
  Song(
    id: '2',
    title: 'Pescador de Hombres',
    artist: 'Cesáreo Gabaráin',
    keyName: 'D',
    category: 'Entrada',
  ),
  Song(
    id: '3',
    title: 'Alabaré',
    artist: 'Tradicional',
    keyName: 'A',
    category: 'Alabanza',
  ),
  Song(
    id: '4',
    title: 'Cordero de Dios',
    artist: 'Misa',
    keyName: 'E',
    category: 'Comunión',
  ),
  Song(
    id: '5',
    title: 'Ven, Espíritu Santo',
    artist: 'Ministerio',
    keyName: 'C',
    category: 'Pentecostés',
  ),
  Song(
    id: '6',
    title: 'Nadie te ama como yo',
    artist: 'Martín Valverde',
    keyName: 'F',
    category: 'Adoración',
  ),
];
