import '../../../core/api/api_client.dart';
import '../../../core/format.dart';
import '../domain/resource.dart';

class CatalogRepository {
  CatalogRepository(this._api);

  final ApiClient _api;

  Future<List<Resource>> resources() async {
    final json = await _api.get('/resources', query: {'per_page': 100});
    return [
      for (final item in json['data'] as List) Resource.fromJson(item as Json),
    ];
  }

  Future<Resource> resource(int id) async =>
      Resource.fromJson((await _api.get('/resources/$id'))['data'] as Json);

  /// Ids of the resources that still have room on [day].
  Future<Set<int>> freeOn(DateTime day, int partySize) async {
    final json = await _api.get(
      '/search',
      query: {'date': isoDay(day), 'party_size': partySize},
    );
    return {
      for (final item in json['data'] as List)
        (item as Json)['resource_id'] as int,
    };
  }

  Future<List<Slot>> availability(
    int resourceId,
    DateTime from,
    DateTime to,
  ) async {
    final json = await _api.get(
      '/resources/$resourceId/availability',
      query: {'from': isoDay(from), 'to': isoDay(to)},
    );
    return [
      for (final item in json['data'] as List) Slot.fromJson(item as Json),
    ];
  }
}
