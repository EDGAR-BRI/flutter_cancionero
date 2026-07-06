import '../../models/song.dart';
import '../api/api_client.dart';
import '../local/cache_store.dart';

class SongsRepository {
  SongsRepository({
    required ApiClient apiClient,
    required CacheStore cacheStore,
  }) : _api = apiClient,
       _cache = cacheStore;

  final ApiClient _api;
  final CacheStore _cache;

  static const _cacheKey = 'songs_v1';

  static String _detailCacheKey(String id) => 'song_detail_v1__$id';

  List<Song> getCachedSongs() {
    final cached = _cache.readJsonList(_cacheKey);
    if (cached == null) return const [];
    return cached.map(Song.fromJson).toList(growable: false);
  }

  Future<List<Song>> fetchSongs() async {
    final json = await _api.getJsonList('/songs');
    final maps = json
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList(growable: false);

    await _cache.writeJsonList(_cacheKey, maps);
    return maps.map(Song.fromJson).toList(growable: false);
  }

  Song? getCachedSongDetail(String id) {
    final cached = _cache.readJsonObject(_detailCacheKey(id));
    if (cached == null) return null;
    return Song.fromJson(cached);
  }

  Future<Song> fetchSongDetail(String id) async {
    final json = await _api.getJsonObject('/songs/$id');
    await _cache.writeJsonObject(_detailCacheKey(id), json);
    return Song.fromJson(json);
  }
}
