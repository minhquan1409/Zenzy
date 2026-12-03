import 'package:flutter/foundation.dart';
import '../../../core/error/app_exception.dart';
import '../model/event_model.dart';
import '../repository/event_repository.dart';

class EventListViewModel extends ChangeNotifier {
  final EventRepository _repository;

  EventListViewModel(this._repository);

  bool _isLoading = false;
  String? _errorMessage;
  List<EventModel> _events = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<EventModel> get events => _events;

  Future<void> loadNearby(double lat, double lng) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _events = await _repository.getNearbyEvents(latitude: lat, longitude: lng);
    } on AppException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}