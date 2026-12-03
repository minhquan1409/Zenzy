import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../core/config/env.dart';
import '../core/constants/socket_events.dart';

class SocketService {
  io.Socket? _socket;

  final _connectionReadyController =
      StreamController.broadcast();
  final _connectionErrorController =
      StreamController.broadcast();
  final _locationUpdateController =
      StreamController.broadcast();
  final _locationHideController =
      StreamController.broadcast();
  final _eventUpdatedController =
      StreamController.broadcast();
  final _chatMessageController =
      StreamController.broadcast();
  final _notificationController =
      StreamController.broadcast();

  Stream get onConnectionReady =>
      _connectionReadyController.stream;
  Stream get onConnectionError =>
      _connectionErrorController.stream;
  Stream get onLocationUpdate =>
      _locationUpdateController.stream;
  Stream get onLocationHide =>
      _locationHideController.stream;
  Stream get onEventUpdated =>
      _eventUpdatedController.stream;
  Stream get onChatMessage =>
      _chatMessageController.stream;
  Stream  get onNotificationNew =>
      _notificationController.stream;

  bool get isConnected => _socket?.connected ?? false;

  void connect(String accessToken) {
    disconnect();

    // Kết nối tới host gốc (không có /v1), path /socket.io/, truyền auth: { token }
    _socket = io.io(
      Env.socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .setPath('/socket.io/')
          .setAuth({'token': accessToken})
          .enableReconnection()
          .build(),
    );

    _socket!.on('connection:ready', (data) {
      debugPrint('SOCKET READY: $data');
      if (data is Map) {
        _connectionReadyController.add(Map<String, dynamic>.from(data));
      }
    });

    _socket!.on('connection:error', (data) {
      debugPrint('SOCKET ERROR: $data');
      if (data is Map) {
        _connectionErrorController.add(Map<String, dynamic>.from(data));
      }
    });

    _socket!.on(SocketEvents.locationUpdate, (data) {
      if (data is Map) {
        _locationUpdateController.add(Map<String, dynamic>.from(data));
      }
    });

    _socket!.on(SocketEvents.locationHide, (data) {
      if (data is Map) {
        _locationHideController.add(Map<String, dynamic>.from(data));
      }
    });

    _socket!.on(SocketEvents.eventCreated, (data) {
      if (data is Map) {
        _eventUpdatedController.add(Map<String, dynamic>.from(data));
      }
    });

    _socket!.on(SocketEvents.eventUpdated, (data) {
      if (data is Map) {
        _eventUpdatedController.add(Map<String, dynamic>.from(data));
      }
    });

    _socket!.on(SocketEvents.chatMessage, (data) {
      if (data is Map) {
        _chatMessageController.add(Map<String, dynamic>.from(data));
      }
    });

    _socket!.on(SocketEvents.notificationNew, (data) {
      if (data is Map) {
        _notificationController.add(Map<String, dynamic>.from(data));
      }
    });

    _socket!.connect();
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }
}