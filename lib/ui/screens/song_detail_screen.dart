import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/song.dart';
import '../../data/repositories/songs_repository.dart';
import '../../theme/app_colors.dart';
import '../../ui/widgets/chordpro/chordpro_renderer.dart';
import '../../utils/music.dart';

class SongDetailScreen extends StatefulWidget {
  const SongDetailScreen({super.key, required this.song});

  final Song song;

  @override
  State<SongDetailScreen> createState() => _SongDetailScreenState();
}

class _SongDetailScreenState extends State<SongDetailScreen> {
  Song? _song;
  bool _loading = true;
  String? _error;
  late String _currentKey;
  bool _showChords = true;
  bool _toolsOpen = false;

  String? _cachedBaseKey;
  String? _cachedCurrentKey;
  String? _cachedRawContent;
  String _cachedDisplayedContent = '';

  @override
  void initState() {
    super.initState();
    _song = widget.song;
    _currentKey = widget.song.keyName;

    final repository = context.read<SongsRepository>();
    final cached = repository.getCachedSongDetail(widget.song.id);
    if (cached != null) {
      _song = cached;
      _loading = false;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refresh();
    });
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final repository = context.read<SongsRepository>();
    try {
      final fresh = await repository.fetchSongDetail(widget.song.id);
      if (!mounted) return;
      setState(() {
        _song = fresh;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final song = _song ?? widget.song;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 1024;

    final baseKey = song.keyName.trim();
    final displayedContent = _getDisplayedContent(song, baseKey);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Text(
          song.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: AppColors.textMain),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: Colors.white.withValues(alpha: 0.10),
          ),
        ),
      ),
      floatingActionButton: _SongToolsFab(
        isOpen: _toolsOpen,
        showChords: _showChords,
        onToggleOpen: () {
          setState(() {
            _toolsOpen = !_toolsOpen;
          });
        },
        onTransposeDown: baseKey.isEmpty
            ? null
            : () {
                setState(() {
                  _currentKey = Music.getTransposedKey(_currentKey, -1);
                });
              },
        onTransposeUp: baseKey.isEmpty
            ? null
            : () {
                setState(() {
                  _currentKey = Music.getTransposedKey(_currentKey, 1);
                });
              },
        onToggleChords: () {
          setState(() {
            _showChords = !_showChords;
            _toolsOpen = false;
          });
        },
      ),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1400),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _HeaderLyric(
                        title: song.title,
                        artist: song.artist,
                        keyName: _currentKey.isEmpty
                            ? song.keyName
                            : _currentKey,
                        category: song.category,
                      ),
                      const SizedBox(height: 16),
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _LyricsPanel(
                                content: displayedContent,
                                loading: _loading,
                                error: _error,
                                onRetry: _refresh,
                                showChords: _showChords,
                              ),
                            ),
                            const SizedBox(width: 16),
                            SizedBox(
                              width: 380,
                              child: _YouTubeCard(url: song.youtubeUrl),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            _LyricsPanel(
                              content: displayedContent,
                              loading: _loading,
                              error: _error,
                              onRetry: _refresh,
                              showChords: _showChords,
                            ),
                            const SizedBox(height: 16),
                            _YouTubeCard(url: song.youtubeUrl),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (_toolsOpen)
              ModalBarrier(
                dismissible: true,
                color: Colors.transparent,
                onDismiss: () {
                  setState(() {
                    _toolsOpen = false;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  String _getDisplayedContent(Song song, String baseKey) {
    final raw = song.content ?? '';
    final current = _currentKey;

    if (_cachedRawContent == raw &&
        _cachedBaseKey == baseKey &&
        _cachedCurrentKey == current) {
      return _cachedDisplayedContent;
    }

    final next =
        (raw.trim().isNotEmpty &&
            baseKey.isNotEmpty &&
            current.isNotEmpty &&
            baseKey != current)
        ? Music.transposeText(raw, baseKey, current)
        : raw;

    _cachedRawContent = raw;
    _cachedBaseKey = baseKey;
    _cachedCurrentKey = current;
    _cachedDisplayedContent = next;
    return next;
  }
}

class _SongToolsFab extends StatelessWidget {
  const _SongToolsFab({
    required this.isOpen,
    required this.showChords,
    required this.onToggleOpen,
    required this.onTransposeDown,
    required this.onTransposeUp,
    required this.onToggleChords,
  });

  final bool isOpen;
  final bool showChords;
  final VoidCallback onToggleOpen;
  final VoidCallback? onTransposeDown;
  final VoidCallback? onTransposeUp;
  final VoidCallback? onToggleChords;

  @override
  Widget build(BuildContext context) {
    // Build an expandable FAB without extra dependencies.
    final children = <Widget>[];

    if (isOpen) {
      children.addAll([
        _FabAction(
          heroTag: 'fab_transpose_up',
          tooltip: 'Subir tono',
          icon: Icons.add,
          onPressed: onTransposeUp,
        ),
        const SizedBox(height: 6),
        _FabAction(
          heroTag: 'fab_transpose_down',
          tooltip: 'Bajar tono',
          icon: Icons.remove,
          onPressed: onTransposeDown,
        ),
        const SizedBox(height: 6),
        _FabAction(
          heroTag: 'fab_toggle_chords',
          tooltip: showChords ? 'Ocultar acordes' : 'Mostrar acordes',
          icon: Icons.piano_outlined,
          onPressed: onToggleChords,
        ),
        const SizedBox(height: 8),
      ]);
    }

    children.add(
      FloatingActionButton(
        heroTag: 'fab_main',
        onPressed: onToggleOpen,
        child: Icon(isOpen ? Icons.close : Icons.tune),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: children,
    );
  }
}

class _FabAction extends StatelessWidget {
  const _FabAction({
    required this.heroTag,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String heroTag;
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.small(
      heroTag: heroTag,
      onPressed: onPressed,
      tooltip: tooltip,
      child: Icon(icon),
    );
  }
}

class _HeaderLyric extends StatelessWidget {
  const _HeaderLyric({
    required this.title,
    required this.artist,
    required this.keyName,
    required this.category,
  });

  final String title;
  final String artist;
  final String keyName;
  final String category;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            artist,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Pill(text: 'Tom: $keyName'),
              _Pill(text: 'Categoría: $category'),
            ],
          ),
        ],
      ),
    );
  }
}

class _LyricsPanel extends StatelessWidget {
  const _LyricsPanel({
    required this.content,
    required this.loading,
    required this.error,
    required this.onRetry,
    required this.showChords,
  });

  final String? content;
  final bool loading;
  final String? error;
  final VoidCallback onRetry;
  final bool showChords;

  @override
  Widget build(BuildContext context) {
    final hasContent = content != null && content!.trim().isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Letra / acordes',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          if (error != null) ...[
            Text(
              'No se pudo sincronizar (mostrando cache si existe).',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 6),
            Text(
              error!,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ),
            const SizedBox(height: 10),
          ] else if (loading) ...[
            Row(
              children: [
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 10),
                Text(
                  'Cargando…',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          if (!hasContent && !loading)
            Text(
              'Sin letra disponible para esta canción.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            )
          else if (hasContent)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
              ),
              child: ChordProRenderer(
                content: content!,
                showChords: showChords,
              ),
            ),
        ],
      ),
    );
  }
}

class _YouTubeCard extends StatelessWidget {
  const _YouTubeCard({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final value = url?.trim();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YouTube',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          if (value == null || value.isEmpty)
            Text(
              'Sin enlace.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            )
          else
            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          const SizedBox(height: 10),
          Container(
            height: 210,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: const Center(
              child: Icon(
                Icons.play_circle_outline,
                size: 52,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
