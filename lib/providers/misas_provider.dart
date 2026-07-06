import 'package:flutter/foundation.dart';

import '../data/repositories/misas_repository.dart';
import '../models/misa.dart';

class MisasProvider extends ChangeNotifier {
  MisasProvider({required MisasRepository repository}) : _repo = repository {
    Future.microtask(load);
  }

  final MisasRepository _repo;

  List<Misa> _misas = const [];
  bool _loading = false;
  String? _error;

  List<Misa> get misas => _misas;
  bool get loading => _loading;
  String? get error => _error;

  bool _loadedOnce = false;

  Future<void> load() async {
    if (_loading) return;

    _loading = true;
    _error = null;

    if (!_loadedOnce) {
      _misas = _repo.getCachedMisas();
      _loadedOnce = true;
      notifyListeners();
    }

    try {
      final fresh = await _repo.fetchMisas();
      _misas = fresh;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
