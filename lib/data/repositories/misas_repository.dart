import '../../models/misa.dart';
import '../api/api_client.dart';
import '../local/cache_store.dart';

class MisasRepository {
  MisasRepository({
    required ApiClient apiClient,
    required CacheStore cacheStore,
  }) : _api = apiClient,
       _cache = cacheStore;

  final ApiClient _api;
  final CacheStore _cache;

  static const _cacheKey = 'misas_v1';

  List<Misa> getCachedMisas() {
    final cached = _cache.readJsonList(_cacheKey);
    if (cached == null) return const [];
    return cached.map(Misa.fromJson).toList(growable: false);
  }

  Future<List<Misa>> fetchMisas() async {
    final json = await _api.getJsonList('/misas');
    final maps = json
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList(growable: false);

    await _cache.writeJsonList(_cacheKey, maps);
    return maps.map(Misa.fromJson).toList(growable: false);
  }
}
