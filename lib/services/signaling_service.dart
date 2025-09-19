//lib/services/signaling_service.dart

import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:video_application/utils/constants.dart';
import 'dart:async';

class SignalingService {
  late IO.Socket socket;
  String? _currentPhoneNumber;
  final StreamController<String> _incomingCallController = StreamController<String>.broadcast();
  
  // Streams
  Stream<String> get incomingCallStream => _incomingCallController.stream;
  final StreamController<String> _statusController = StreamController<String>.broadcast();
  Stream<String> get statusStream => _statusController.stream;

  void initialize(String phoneNumber) {
    _currentPhoneNumber = phoneNumber;
    
    socket = IO.io(websocketUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': true,
    });

    socket.onConnect((_) {
      print('🔌 Connected to signaling server');
      _statusController.add('Connected to server');
      socket.emit('register', phoneNumber);
    });

    socket.on('registered', (data) {
      print('✅ Registered successfully: $phoneNumber');
      _statusController.add('Registered: $phoneNumber');
    });

    // Incoming call handling
    socket.on('incoming_call', (data) {
      print('📞 Incoming call from: ${data['from']}');
      _incomingCallController.add(data['from']);
    });

    socket.on('answer', (data) {
      print('✅ Call answered');
      _statusController.add('Call connected');
    });

    socket.on('error', (data) {
      print('❌ Error: ${data['message']}');
      _statusController.add('Error: ${data['message']}');
    });

    socket.onDisconnect((_) => _statusController.add('Disconnected from server'));
  }

  Future<void> makeCall(String targetPhoneNumber) async {
    if (_currentPhoneNumber == null) {
      throw Exception('Not registered. Call initialize() first.');
    }

    _statusController.add('Calling $targetPhoneNumber...');
    socket.emit('call', {
      'sdp': null, // WebRTC service will handle SDP
      'type': 'offer',
      'to': targetPhoneNumber,
      'from': _currentPhoneNumber,
    });
  }

  void acceptCall(String callerId) {
    // WebRTC service will handle the actual answer
    socket.emit('answer', {
      'sdp': null, // WebRTC service will handle SDP
      'type': 'answer',
      'to': callerId,
    });
    _statusController.add('Call accepted');
  }

  void rejectCall(String callerId) {
    socket.emit('hangup', {
      'to': callerId,
      'from': _currentPhoneNumber,
    });
    _statusController.add('Call rejected');
  }

  // Fixed: Add missing declineCall() method
  void declineCall() {
    socket.emit('hangup', {
      'from': _currentPhoneNumber,
    });
    _statusController.add('Call declined');
  }

  void hangup() {
    socket.emit('hangup', {
      'from': _currentPhoneNumber,
    });
    _statusController.add('Call ended');
  }

  void dispose() {
    _incomingCallController.close();
    _statusController.close();
    socket.dispose();
  }
}