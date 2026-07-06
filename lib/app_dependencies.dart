import 'data/api/api_client.dart';
import 'data/local/cache_store.dart';
import 'data/repositories/misas_repository.dart';
import 'data/repositories/songs_repository.dart';

class AppDependencies {
  AppDependencies({
    required this.songsRepository,
    required this.misasRepository,
  });

  final SongsRepository songsRepository;
  final MisasRepository misasRepository;

  static AppDependencies production({ApiClient? apiClient, CacheStore? cache}) {
    final client = apiClient ?? ApiClient();
    final store = cache ?? CacheStore.instance;

    return AppDependencies(
      songsRepository: SongsRepository(apiClient: client, cacheStore: store),
      misasRepository: MisasRepository(apiClient: client, cacheStore: store),
    );
  }

  static AppDependencies fake({
    SongsRepository? songsRepository,
    MisasRepository? misasRepository,
  }) {
    final store = CacheStore.initMemory();
    final client = _NoopApiClient();

    return AppDependencies(
      songsRepository:
          songsRepository ??
          SongsRepository(apiClient: client, cacheStore: store),
      misasRepository:
          misasRepository ??
          MisasRepository(apiClient: client, cacheStore: store),
    );
  }
}

class _NoopApiClient extends ApiClient {
  @override
  Future<List<dynamic>> getJsonList(
    String path, {
    Map<String, String>? query,
  }) async {
    return const [];
  }

  @override
  Future<Map<String, dynamic>> getJsonObject(
    String path, {
    Map<String, String>? query,
  }) async {
    return const <String, dynamic>{};
  }
}
