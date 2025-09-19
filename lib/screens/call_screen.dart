//lib/screens/call_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:video_application/services/signaling_service.dart';
import 'package:video_application/services/webrtc_service.dart';

class CallScreen extends StatefulWidget {
  final SignalingService signalingService;
  final bool isCaller;
  final String? targetPhoneNumber;

  const CallScreen({
    super.key,
    required this.signalingService,
    this.isCaller = false,
    this.targetPhoneNumber,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  final WebRTCService _webrtcService = WebRTCService();
  Timer? _timer;
  Duration _callDuration = Duration.zero;
  bool _isMuted = false;
  bool _isVideoEnabled = true;
  bool _isSpeakerOn = true;
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    _initializeCall();
    _startTimer();
  }

  Future<void> _initializeCall() async {
    try {
      await _webrtcService.initialize();
      
      _webrtcService.onRemoteStream = (stream) {
        if (mounted) setState(() => _isConnected = true);
      };

      await _webrtcService.startLocalStream();

      if (widget.isCaller && widget.targetPhoneNumber != null) {
        await widget.signalingService.makeCall(widget.targetPhoneNumber!);
        await _webrtcService.makeOffer();
      }

      if (!widget.isCaller) {
        widget.signalingService.incomingCallStream.listen((callerId) {
          if (mounted) _acceptCall(callerId);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Call failed: $e')),
        );
      }
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) setState(() => _callDuration += const Duration(seconds: 1));
    });
  }

  Future<void> _acceptCall(String callerId) async {
    try {
      await _webrtcService.createAnswer();
      widget.signalingService.acceptCall(callerId);
    } catch (e) {
      print('Accept call error: $e');
    }
  }

  void _toggleMute() {
    setState(() => _isMuted = !_isMuted);
    _webrtcService.localStream?.getAudioTracks().forEach((track) {
      track.enabled = !_isMuted;
    });
  }

  void _toggleVideo() {
    setState(() => _isVideoEnabled = !_isVideoEnabled);
    _webrtcService.localStream?.getVideoTracks().forEach((track) {
      track.enabled = _isVideoEnabled;
    });
  }

  // Fixed: Add speaker toggle functionality
  void _toggleSpeaker() {
    setState(() => _isSpeakerOn = !_isSpeakerOn);
    // Note: Speaker control is platform-specific and may require additional implementation
    print('Speaker: $_isSpeakerOn');
  }

  // Fixed: Add camera switch functionality
  void _switchCamera() {
    _webrtcService.switchCamera();
  }

  void _endCall() {
    _timer?.cancel();
    widget.signalingService.hangup();
    _webrtcService.close();
    if (mounted) Navigator.pop(context);
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '${duration.inHours > 0 ? '${duration.inHours}:$minutes' : ''}$minutes:$seconds';
  }

  Widget _buildCallControls() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildControlButton(
              icon: _isMuted ? Icons.mic : Icons.mic_off,
              color: _isMuted ? Colors.grey : Colors.white,
              backgroundColor: _isMuted ? Colors.grey.withOpacity(0.3) : Colors.blue.withOpacity(0.3),
              onPressed: _toggleMute,
            ),
            _buildControlButton(
              icon: _isVideoEnabled ? Icons.videocam : Icons.videocam_off,
              color: _isVideoEnabled ? Colors.white : Colors.grey,
              backgroundColor: _isVideoEnabled ? Colors.green.withOpacity(0.3) : Colors.grey.withOpacity(0.3),
              onPressed: _toggleVideo,
            ),
            // Fixed: Add speaker button
            _buildControlButton(
              icon: _isSpeakerOn ? Icons.volume_up : Icons.volume_off,
              color: Colors.white,
              backgroundColor: Colors.purple.withOpacity(0.3),
              onPressed: _toggleSpeaker,
            ),
            // Fixed: Add camera switch button
            _buildControlButton(
              icon: Icons.switch_camera,
              color: Colors.white,
              backgroundColor: Colors.orange.withOpacity(0.3),
              onPressed: _switchCamera,
            ),
            _buildControlButton(
              icon: Icons.call_end,
              color: Colors.white,
              backgroundColor: Colors.red,
              onPressed: _endCall,
              size: 32,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required Color color,
    required Color backgroundColor,
    required VoidCallback onPressed,
    double size = 24,
  }) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: color, size: size),
        onPressed: onPressed,
        padding: EdgeInsets.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Remote video
          Positioned.fill(
            child: _isConnected
                ? RTCVideoView(_webrtcService.remoteRenderer, 
                    mirror: false,
                    objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover)
                : const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Colors.white),
                        SizedBox(height: 20),
                        Text('Connecting...', style: TextStyle(color: Colors.white, fontSize: 16)),
                      ],
                    ),
                  ),
          ),
          
          // Local video (PIP)
          if (_isVideoEnabled)
            Positioned(
              top: 50,
              right: 20,
              width: 120,
              height: 160,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: RTCVideoView(_webrtcService.localRenderer, 
                    mirror: true,
                    objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover),
                ),
              ),
            ),

          // Call info
          Positioned(
            top: MediaQuery.of(context).padding.top + 20,
            left: 20,
            right: 20,
            child: Column(
              children: [
                Text(
                  widget.isCaller ? (widget.targetPhoneNumber ?? 'Unknown') : 'Incoming Call',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 5),
                Text(_formatDuration(_callDuration), 
                  style: const TextStyle(color: Colors.white70, fontSize: 14)),
              ],
            ),
          ),

          // Controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildCallControls(),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _webrtcService.close();
    super.dispose();
  }
}