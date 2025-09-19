//lib/widgets/video_renderer.dart

import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:video_application/services/webrtc_service.dart';

/// Reusable WebRTC video renderer widget
/// Handles both local and remote video streams with proper error handling
class VideoRenderer extends StatefulWidget {
  final WebRTCService webrtcService;
  final bool isLocal; // true for local video, false for remote
  final bool mirror; // Mirror local video horizontally
  final double? width;
  final double? height;
  final RTCVideoViewObjectFit fit; // Fixed: Changed from BoxFit to RTCVideoViewObjectFit

  const VideoRenderer({
    super.key,
    required this.webrtcService,
    this.isLocal = false,
    this.mirror = false,
    this.width,
    this.height,
    this.fit = RTCVideoViewObjectFit.RTCVideoViewObjectFitCover, // Fixed: Use RTCVideoViewObjectFit
  });

  @override
  _VideoRendererState createState() => _VideoRendererState();
}

class _VideoRendererState extends State<VideoRenderer> {
  RTCVideoRenderer _renderer = RTCVideoRenderer();
  bool _isInitialized = false;
  bool _hasStream = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeRenderer();
  }

  Future<void> _initializeRenderer() async {
    try {
      await _renderer.initialize();
      setState(() {
        _isInitialized = true;
      });

      // Set the appropriate stream
      if (widget.isLocal) {
        _renderer.srcObject = widget.webrtcService.localStream;
      } else {
        _renderer.srcObject = widget.webrtcService.remoteRenderer.srcObject;
      }

      // Listen for stream changes
      if (widget.isLocal) {
        widget.webrtcService.localStream?.getTracks().forEach((track) {
          track.onEnded = () {
            setState(() {
              _hasStream = false;
            });
          };
        });
      }

      setState(() {
        _hasStream = widget.webrtcService.localStream != null ||
            widget.webrtcService.remoteRenderer.srcObject != null;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to initialize video: $e';
      });
      print('VideoRenderer Error: $e');
    }
  }

  @override
  void didUpdateWidget(VideoRenderer oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update stream if it changes
    if (_isInitialized) {
      if (widget.isLocal) {
        _renderer.srcObject = widget.webrtcService.localStream;
      } else {
        _renderer.srcObject = widget.webrtcService.remoteRenderer.srcObject;
      }
      setState(() {
        _hasStream = _renderer.srcObject != null;
      });
    }
  }

  @override
  void dispose() {
    _renderer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2,
          ),
        ),
      );
    }

    if (_error != null) {
      return Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.videocam_off, color: Colors.white, size: 48),
              const SizedBox(height: 8),
              Text(
                _error!,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    if (!_hasStream) {
      return Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.isLocal ? Icons.videocam : Icons.person,
                color: Colors.white70,
                size: 48,
              ),
              const SizedBox(height: 8),
              Text(
                widget.isLocal ? 'Initializing camera...' : 'Waiting for video...',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: widget.isLocal
            ? Border.all(color: Colors.white, width: 2)
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: RTCVideoView(
          _renderer,
          mirror: widget.mirror,
          objectFit: widget.fit, // Fixed: Now uses RTCVideoViewObjectFit
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}