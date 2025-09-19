//lib/screens/incoming_call_screen.dart

import 'package:flutter/material.dart';
import 'package:video_application/services/signaling_service.dart';

class IncomingCallScreen extends StatelessWidget {
  final SignalingService signalingService;
  final String callerId; // Fixed: Add callerId parameter

  const IncomingCallScreen({
    Key? key, 
    required this.signalingService,
    required this.callerId, // Fixed: Add required callerId parameter
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Incoming Call'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.call, size: 100, color: Colors.teal),
            const SizedBox(height: 20),
            Text(
              'Incoming Call from',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              callerId, // Fixed: Display the caller's phone number
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Decline button
                ElevatedButton(
                  onPressed: () {
                    signalingService.rejectCall(callerId); // Fixed: Pass callerId
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(20),
                  ),
                  child: const Icon(Icons.call_end, size: 30),
                ),
                // Accept button
                ElevatedButton(
                  onPressed: () {
                    signalingService.acceptCall(callerId); // Fixed: Pass callerId
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(20),
                  ),
                  child: const Icon(Icons.call, size: 30),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Tap to accept or decline',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }
}