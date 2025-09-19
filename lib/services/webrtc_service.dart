//lib/services/webrtc_service.dart

import 'dart:async';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:video_application/utils/constants.dart';

class WebRTCService {
  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  RTCVideoRenderer _localRenderer = RTCVideoRenderer();
  RTCVideoRenderer _remoteRenderer = RTCVideoRenderer();
  IO.Socket? _socket;
  
  // Getters
  RTCVideoRenderer get localRenderer => _localRenderer;
  RTCVideoRenderer get remoteRenderer => _remoteRenderer;
  MediaStream? get localStream => _localStream;
  RTCPeerConnection? get peerConnection => _peerConnection;

  // Callbacks
  Function(MediaStream?)? onRemoteStream;
  Function(RTCIceCandidate)? onLocalIceCandidate;
  Function(RTCIceCandidate)? onRemoteIceCandidate;

  Future<void> initialize() async {
    try {
      await _localRenderer.initialize();
      await _remoteRenderer.initialize();
      
      _peerConnection = await createPeerConnection({
        'iceServers': iceServers,
      });

      _peerConnection!.onIceCandidate = (candidate) {
        onLocalIceCandidate?.call(candidate);
        _socket?.emit('ice_candidate', {
          'candidate': candidate.toMap(),
          'to': 'target_phone', // Set dynamically
        });
      };

      _peerConnection!.onTrack = (RTCTrackEvent event) {
        onRemoteStream?.call(event.streams[0]);
        _remoteRenderer.srcObject = event.streams[0];
      };

      _peerConnection!.onConnectionState = (RTCPeerConnectionState state) {
        print('Connection state: $state');
        if (state == RTCPeerConnectionState.RTCPeerConnectionStateConnected) {
          print('✅ WebRTC connection established!');
        } else if (state == RTCPeerConnectionState.RTCPeerConnectionStateFailed) {
          print('❌ WebRTC connection failed!');
        }
      };

      _peerConnection!.onIceConnectionState = (RTCIceConnectionState state) {
        print('ICE connection state: $state');
      };
    } catch (e) {
      print('❌ WebRTC initialization error: $e');
      rethrow;
    }
  }

  Future<void> startLocalStream() async {
    try {
      _localStream = await navigator.mediaDevices.getUserMedia({
        'video': {
          'facingMode': 'user', // Front camera by default
          'width': {'ideal': 640},
          'height': {'ideal': 480},
        },
        'audio': {
          'echoCancellation': true,
          'noiseSuppression': true,
          'autoGainControl': true,
        },
      });

      if (_localStream != null && _peerConnection != null) {
        _localStream!.getTracks().forEach((track) {
          _peerConnection!.addTrack(track, _localStream!);
        });

        _localRenderer.srcObject = _localStream;
        print('✅ Local stream started successfully');
      } else {
        throw Exception('Failed to get local stream or peer connection is null');
      }
    } catch (e) {
      print('❌ Error starting local stream: $e');
      rethrow;
    }
  }

  Future<void> makeOffer() async {
    try {
      if (_peerConnection == null) {
        throw Exception('Peer connection not initialized');
      }

      final offer = await _peerConnection!.createOffer({
        'offerToReceiveAudio': true,
        'offerToReceiveVideo': true,
      });

      await _peerConnection!.setLocalDescription(offer);
      
      _socket?.emit('offer', {
        'sdp': offer.toMap()['sdp'],
        'type': offer.toMap()['type'] ?? offer.type,
      });
      print('📤 Offer created and sent: ${offer.type}');
    } catch (e) {
      print('❌ Error creating offer: $e');
      rethrow;
    }
  }

  Future<void> setRemoteDescription(Map<String, dynamic> sdpData) async {
    try {
      if (_peerConnection == null) {
        throw Exception('Peer connection not initialized');
      }

      final sdp = sdpData['sdp'] as String?;
      final type = sdpData['type'] as String?;
      
      if (sdp != null && type != null) {
        final sessionDescription = RTCSessionDescription(sdp, type);
        await _peerConnection!.setRemoteDescription(sessionDescription);
        print('✅ Remote description set: $type');
      } else {
        throw Exception('Invalid SDP data received');
      }
    } catch (e) {
      print('❌ Error setting remote description: $e');
      rethrow;
    }
  }

  Future<void> createAnswer() async {
    try {
      if (_peerConnection == null) {
        throw Exception('Peer connection not initialized');
      }

      final answer = await _peerConnection!.createAnswer({
        'offerToReceiveAudio': true,
        'offerToReceiveVideo': true,
      });

      await _peerConnection!.setLocalDescription(answer);
      
      _socket?.emit('answer', {
        'sdp': answer.toMap()['sdp'],
        'type': answer.toMap()['type'] ?? answer.type,
      });
      print('📤 Answer created and sent: ${answer.type}');
    } catch (e) {
      print('❌ Error creating answer: $e');
      rethrow;
    }
  }

  Future<void> addIceCandidate(RTCIceCandidate candidate) async {
    try {
      if (_peerConnection != null) {
        await _peerConnection!.addCandidate(candidate);
        print('✅ ICE candidate added');
      } else {
        print('⚠️ Peer connection not available for ICE candidate');
      }
    } catch (e) {
      print('❌ Error adding ICE candidate: $e');
    }
  }

  void setSignalingSocket(IO.Socket socket) {
    _socket = socket;
    print('🔌 Signaling socket set');
  }

  Future<void> switchCamera() async {
    try {
      if (_localStream == null || _peerConnection == null) {
        throw Exception('Local stream or peer connection not ready');
      }

      final senders = await _peerConnection!.getSenders();
      final videoSender = senders.firstWhere(
        (sender) => sender.track?.kind == 'video',
        orElse: () => throw Exception('No video sender found'),
      );

      final devices = await navigator.mediaDevices.enumerateDevices();
      final videoDevices = devices.where((device) => device.kind == 'videoinput').toList();
      
      if (videoDevices.length < 2) {
        throw Exception('Only one camera available');
      }

      final currentDeviceId = videoSender.track?.label;
      final newDeviceId = videoDevices[0].deviceId != currentDeviceId 
        ? videoDevices[0].deviceId 
        : videoDevices[1].deviceId;

      final newStream = await navigator.mediaDevices.getUserMedia({
        'video': {
          'deviceId': {'exact': newDeviceId},
          'width': {'ideal': 640},
          'height': {'ideal': 480},
        },
        'audio': false,
      });

      if (newStream.getVideoTracks().isNotEmpty) {
        final newVideoTrack = newStream.getVideoTracks().first;
        await videoSender.replaceTrack(newVideoTrack);
        print('🔄 Camera switched successfully');
      }
    } catch (e) {
      print('❌ Error switching camera: $e');
    }
  }

  Future<void> toggleAudio(bool enable) async {
    try {
      if (_localStream != null) {
        final audioTrack = _localStream!.getAudioTracks().firstOrNull;
        if (audioTrack != null) {
          audioTrack.enabled = enable;
          print('🔊 Audio ${enable ? 'enabled' : 'disabled'}');
        }
      }
    } catch (e) {
      print('❌ Error toggling audio: $e');
    }
  }

  Future<void> toggleVideo(bool enable) async {
    try {
      if (_localStream != null) {
        final videoTrack = _localStream!.getVideoTracks().firstOrNull;
        if (videoTrack != null) {
          videoTrack.enabled = enable;
          print('📹 Video ${enable ? 'enabled' : 'disabled'}');
        }
      }
    } catch (e) {
      print('❌ Error toggling video: $e');
    }
  }

  Future<void> close() async {
    try {
      if (_localStream != null) {
        for (final track in _localStream!.getTracks()) {
          await track.stop();
        }
      }
      
      await _peerConnection?.close();
      await _localRenderer.dispose();
      await _remoteRenderer.dispose();
      
      _localStream = null;
      _peerConnection = null;
      _socket = null;
      
      print('🔒 WebRTC connection closed successfully');
    } catch (e) {
      print('⚠️ Error during cleanup: $e');
    }
  }

  // Helper methods
  MediaStreamTrack? get firstAudioTrack => _localStream?.getAudioTracks().firstOrNull;
  MediaStreamTrack? get firstVideoTrack => _localStream?.getVideoTracks().firstOrNull;

  // Fixed: Remove null-aware operators since connectionState is non-nullable
  bool get isConnected => _peerConnection?.connectionState == RTCPeerConnectionState.RTCPeerConnectionStateConnected;
  bool get isConnecting => _peerConnection?.connectionState == RTCPeerConnectionState.RTCPeerConnectionStateConnecting;
}

// Extension for null-safe firstOrNull
extension ListExtension<T> on List<T> {
  T? get firstOrNull => isNotEmpty ? first : null;
}