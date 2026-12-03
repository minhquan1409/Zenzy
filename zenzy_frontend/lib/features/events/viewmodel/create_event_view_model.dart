import 'package:flutter/foundation.dart';
import '../../../core/error/app_exception.dart';
import '../model/event_model.dart';
import '../repository/event_repository.dart';

class CreateEventViewModel extends ChangeNotifier {
  final EventRepository _repository;

  CreateEventViewModel(this._repository);

  bool _isSubmitting = false;
  String? _errorMessage;

  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Future<EventModel?> submit({
    required String title,
    required String type,
    required String description,
    required double latitude,
    required double longitude,
    required String placeName,
    required DateTime startTime,
    required DateTime endTime,
    required bool isLive,
    int? maxParticipants,
    String audience = 'EVERYONE',
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _repository.createEvent(
        title: title,
        type: type,
        description: description,
        latitude: latitude,
        longitude: longitude,
        placeName: placeName,
        startTime: startTime,
        endTime: endTime,
        isLive: isLive,
        maxParticipants: maxParticipants,
        audience: audience,
      );
    } on AppException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'Không thể tạo sự kiện lúc này. Vui lòng thử lại.';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}