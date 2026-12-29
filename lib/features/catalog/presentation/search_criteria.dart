import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the search tab filters on. The home page fills it before opening the tab.
class SearchCriteria {
  const SearchCriteria({
    this.day,
    this.establishment,
    this.type,
    this.partySize = 1,
    this.expanded = false,
  });

  final DateTime? day;
  final String? establishment;
  final String? type;
  final int partySize;

  /// On a phone the fields would push the results off the screen.
  final bool expanded;

  SearchCriteria copyWith({
    DateTime? Function()? day,
    String? Function()? establishment,
    String? Function()? type,
    int? partySize,
    bool? expanded,
  }) => SearchCriteria(
    day: day == null ? this.day : day(),
    establishment: establishment == null ? this.establishment : establishment(),
    type: type == null ? this.type : type(),
    partySize: partySize ?? this.partySize,
    expanded: expanded ?? this.expanded,
  );
}

final searchCriteriaProvider = StateProvider<SearchCriteria>(
  (ref) => const SearchCriteria(),
);
