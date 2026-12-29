import '../../../core/api/api_client.dart';
import '../../catalog/domain/resource.dart';

class FavoritesRepository {
  FavoritesRepository(this._api);

  final ApiClient _api;

  Future<List<Resource>> list() async {
    final json = await _api.get('/me/favorites');
    return [
      for (final item in json['data'] as List) Resource.fromJson(item as Json),
    ];
  }

  Future<void> add(String id) async => _api.put('/me/favorites/$id');

  Future<void> remove(String id) async => _api.delete('/me/favorites/$id');
}
