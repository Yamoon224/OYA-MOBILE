import '../../../core/api/api_client.dart';
import '../../../core/format.dart';
import '../domain/resource.dart';

class CatalogRepository {
  CatalogRepository(this._api);

  final ApiClient _api;

  /// The largest page the API serves.
  static const pageSize = 50;

  /// The whole catalogue, page by page.
  Future<List<Resource>> resources() async {
    final all = <Resource>[];
    for (var page = 1; ; page++) {
      final json = await _api.get(
        '/resources',
        query: {'per_page': pageSize, 'page': page},
      );
      final data = json['data'] as List;
      all.addAll([for (final item in data) Resource.fromJson(item as Json)]);
      if (data.length < pageSize) return all;
    }
  }

  Future<Resource> resource(String id) async =>
      Resource.fromJson((await _api.get('/resources/$id'))['data'] as Json);

  /// Ids of the resources that still have room on [day].
  Future<Set<String>> freeOn(DateTime day, int partySize) async {
    final json = await _api.get(
      '/search',
      query: {'date': isoDay(day), 'party_size': partySize},
    );
    return {
      for (final item in json['data'] as List)
        (item as Json)['resource_id'] as String,
    };
  }

  Future<List<Slot>> availability(
    String resourceId,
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
