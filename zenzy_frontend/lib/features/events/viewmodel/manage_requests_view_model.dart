import 'package:flutter/foundation.dart';
import '../../../core/error/app_exception.dart';
import '../model/participant_model.dart';
import '../repository/event_repository.dart';

class ManageRequestsViewModel extends ChangeNotifier {
  final EventRepository _repository;

  ManageRequestsViewModel(this._repository);

  bool _isLoading = false;
  String? _errorMessage;
  List<ParticipantModel> _requests = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<ParticipantModel> get pendingRequests =>
      _requests.where((r) => r.status == 'PENDING').toList();

  Future<void> loadRequests(String eventId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
          _requests = await _repository.getEventParticipants(
            eventId,
            status: 'PENDING',
          );
        } catch (_) {
          _requests = [];
        } finally {
          _isLoading = false;
          notifyListeners();
        }
  }
  
  Future<bool> respond({
    required String eventId,
    required String requestId,
    required bool approve,
  }) async {
    try {
      await _repository.respondToRequest(
        eventId: eventId,
        requestId: requestId,
        status: approve ? 'APPROVED' : 'REJECTED',
      );
      _requests.removeWhere((r) => r.id == requestId);
      notifyListeners();
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }
}