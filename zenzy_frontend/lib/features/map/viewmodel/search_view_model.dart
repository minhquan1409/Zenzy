import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../events/model/event_model.dart';
import '../../friends/model/friend_model.dart';
import '../../friends/repository/friend_repository.dart';
import '../../shops/model/shop_model.dart';
import '../repository/map_repository.dart';

enum SearchCategoryFilter { all, shops, events, people }

class SearchViewModel extends ChangeNotifier {
  final MapRepository _mapRepository;
  final FriendRepository _friendRepository;

  SearchViewModel(this._mapRepository, this._friendRepository);

  Timer? _debounce;
  String _query = '';
  SearchCategoryFilter _filter = SearchCategoryFilter.all;
  bool _isLoading = false;

  List<ShopModel> _shops = [];
  List<EventModel> _events = [];
  List<FriendModel> _people = [];

  String get query => _query;
  SearchCategoryFilter get filter => _filter;
  bool get isLoading => _isLoading;

  List<ShopModel> get shops =>
      (_filter == SearchCategoryFilter.all ||
              _filter == SearchCategoryFilter.shops)
          ? _shops
          : const [];

  List<EventModel> get events =>
      (_filter == SearchCategoryFilter.all ||
              _filter == SearchCategoryFilter.events)
          ? _events
          : const [];

  List<FriendModel> get people =>
      (_filter == SearchCategoryFilter.all ||
              _filter == SearchCategoryFilter.people)
          ? _people
          : const [];

  bool get hasResults =>
      shops.isNotEmpty || events.isNotEmpty || people.isNotEmpty;

  void setFilter(SearchCategoryFilter value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
  }

  void clear() {
    _debounce?.cancel();
    _query = '';
    _shops = [];
    _events = [];
    _people = [];
    _isLoading = false;
    notifyListeners();
  }

  void onQueryChanged(
    String value, {
    required double latitude,
    required double longitude,
  }) {
    _query = value;
    _debounce?.cancel();

    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _shops = [];
      _events = [];
      _people = [];
      _isLoading = false;
      notifyListeners();
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 350), () {
      _executeSearch(trimmed, latitude: latitude, longitude: longitude);
    });
  }

  Future<void> _executeSearch(
    String q, {
    required double latitude,
    required double longitude,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final results = await Future.wait([
        _mapRepository
            .search(query: q, latitude: latitude, longitude: longitude)
            .catchError((_) => <Map<String, dynamic>>[]),
        if (q.length >= 2)
          _friendRepository
              .searchUsers(q)
              .catchError((_) => <FriendModel>[])
        else
          Future.value(<FriendModel>[]),
      ]);

      final rawItems = results[0] as List;
      final users = results[1] as List<FriendModel>;

      final parsedShops = <ShopModel>[];
      final parsedEvents = <EventModel>[];

      for (final item in rawItems) {
        final itemType = (item['type'] ?? item['entity_type'] ?? '')
            .toString()
            .toUpperCase();
        final data = item['data'] is Map<String, dynamic>
            ? item['data'] as Map<String, dynamic>
            : item;

        if (itemType == 'SHOP' || data.containsKey('address')) {
          parsedShops.add(ShopModel.fromJson(data));
        } else {
          parsedEvents.add(EventModel.fromJson(data));
        }
      }

      _shops = parsedShops;
      _events = parsedEvents;
      _people = users;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}