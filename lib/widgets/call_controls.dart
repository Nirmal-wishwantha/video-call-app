//lib/widgets/call_controls.dart
import 'package:flutter/material.dart';

class CallControls extends StatelessWidget {
  final VoidCallback onMute;
  final VoidCallback onVideoToggle;
  final VoidCallback onSpeakerToggle;
  final VoidCallback onSwitchCamera;
  final VoidCallback onEndCall;
  final bool isMuted;
  final bool isVideoEnabled;
  final bool isSpeakerOn;

  const CallControls({
    super.key,
    required this.onMute,
    required this.onVideoToggle,
    required this.onSpeakerToggle,
    required this.onSwitchCamera,
    required this.onEndCall,
    this.isMuted = false,
    this.isVideoEnabled = true,
    this.isSpeakerOn = true,
  });

  @override
  Widget build(BuildContext context) {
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
              icon: isMuted ? Icons.mic : Icons.mic_off,
              color: isMuted ? Colors.grey : Colors.white,
              backgroundColor: isMuted ? Colors.grey.withOpacity(0.3) : Colors.blue.withOpacity(0.3),
              onPressed: onMute,
            ),
            _buildControlButton(
              icon: isVideoEnabled ? Icons.videocam : Icons.videocam_off,
              color: isVideoEnabled ? Colors.white : Colors.grey,
              backgroundColor: isVideoEnabled ? Colors.green.withOpacity(0.3) : Colors.grey.withOpacity(0.3),
              onPressed: onVideoToggle,
            ),
            _buildControlButton(
              icon: Icons.switch_camera,
              color: Colors.white,
              backgroundColor: Colors.orange.withOpacity(0.3),
              onPressed: onSwitchCamera,
            ),
            _buildControlButton(
              icon: isSpeakerOn ? Icons.volume_up : Icons.volume_off,
              color: Colors.white,
              backgroundColor: Colors.purple.withOpacity(0.3),
              onPressed: onSpeakerToggle,
            ),
            _buildControlButton(
              icon: Icons.call_end,
              color: Colors.white,
              backgroundColor: Colors.red,
              onPressed: onEndCall,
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
}