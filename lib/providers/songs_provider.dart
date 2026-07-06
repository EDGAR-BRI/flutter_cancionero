import 'package:flutter/foundation.dart';

import '../data/repositories/songs_repository.dart';
import '../models/song.dart';

class SongsProvider extends ChangeNotifier {
  SongsProvider({required SongsRepository repository}) : _repo = repository {
    Future.microtask(load);
  }

  final SongsRepository _repo;

  List<Song> _songs = const [];
  bool _loading = false;
  String? _error;

  List<Song> get songs => _songs;
  bool get loading => _loading;
  String? get error => _error;

  bool _loadedOnce = false;

  Future<void> load() async {
    if (_loading) return;

    _loading = true;
    _error = null;

    if (!_loadedOnce) {
      _songs = _repo.getCachedSongs();
      _loadedOnce = true;
      notifyListeners();
    }

    try {
      final fresh = await _repo.fetchSongs();
      _songs = fresh;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
