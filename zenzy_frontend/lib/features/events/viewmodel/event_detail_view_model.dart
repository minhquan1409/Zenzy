import 'package:flutter/foundation.dart';
import '../../../core/error/app_exception.dart';
import '../model/event_model.dart';
import '../model/participant_model.dart';
import '../repository/event_repository.dart';

class EventDetailViewModel extends ChangeNotifier {
  final EventRepository _repository;

  EventDetailViewModel(this._repository);

  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  EventModel? _event;
  String _myStatus = 'NONE'; // 'HOST' | 'NONE' | 'PENDING' | 'APPROVED' | 'REJECTED'
  List<ParticipantModel> _approvedMembers = [];
  int _pendingCount = 0;

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  EventModel? get event => _event;
  String get myStatus => _myStatus;
  List<ParticipantModel> get approvedMembers => _approvedMembers;
  int get pendingCount => _pendingCount;

  Future<void> loadDetail(String eventId, String currentUserId, {EventModel? initial}) async {
    if (initial != null) {
      _event = initial;
      _myStatus = initial.hostId == currentUserId ? 'HOST' : 'NONE';
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final json = await _repository.getEventDetail(eventId);
            _event = EventModel.fromJson(json);

            _approvedMembers = await _repository.getEventParticipants(
              eventId,
              status: 'APPROVED',
            );

            if (_event!.hostId == currentUserId || json['my_status'] == 'HOST') {
              _myStatus = 'HOST';
              final pending = await _repository.getEventParticipants(
                eventId,
                status: 'PENDING',
              );
              _pendingCount = pending.length;
            } else {
              _myStatus = (json['my_status'] ?? 'NONE') as String;
            }
    } on AppException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      // Giữ dữ liệu initial nếu mất mạng tạm thời
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> requestJoin() async {
    if (_event == null) return false;
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.requestToJoin(_event!.id);
      _myStatus = 'PENDING';
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Không thể gửi yêu cầu tham gia.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> cancelEvent() async {
    if (_event == null) return false;
    _isSubmitting = true;
    notifyListeners();
    try {
      await _repository.cancelEvent(_event!.id);
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}