
//lib/screens/join_screen.dart

import 'package:flutter/material.dart';
import 'package:video_application/services/signaling_service.dart';
import 'package:video_application/screens/call_screen.dart';

class JoinScreen extends StatefulWidget {
  final SignalingService signalingService; // Fixed: Add required parameter
  
  const JoinScreen({super.key, required this.signalingService}); // Fixed: Add required parameter

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _targetPhoneController = TextEditingController();
  late SignalingService signalingService;
  bool _isRegistered = false;
  String _status = 'Not registered';

  @override
  void initState() {
    super.initState();
    signalingService = widget.signalingService; // Fixed: Use passed service
    _listenToStatus();
  }

  void _listenToStatus() {
    // Listen for status updates from signaling service
    signalingService.statusStream.listen((status) {
      if (mounted) {
        setState(() {
          _status = status;
        });
        
        // Auto-update registration status
        if (status.contains('Registered')) {
          setState(() {
            _isRegistered = true;
          });
        }
      }
    });
  }

  void _join() {
    final phone = _phoneController.text.trim();
    if (phone.isNotEmpty) {
      // Validate Sri Lankan phone number format (07xxxxxxxx)
      if (phone.startsWith('07') && phone.length == 10) {
        setState(() {
          _status = 'Connecting to server...';
        });
        
        // Fixed: Use 'initialize' instead of 'init'
        signalingService.initialize(phone); // Correct method name
        
        // Show success message after short delay
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() {
              _status = 'Registered: $phone';
              _isRegistered = true;
            });
          }
        });
      } else {
        _showError('Please enter a valid Sri Lankan phone number (07xxxxxxxx)');
      }
    } else {
      _showError('Please enter your phone number');
    }
  }

  void _makeCall() async {
    final target = _targetPhoneController.text.trim();
    if (target.isNotEmpty && _isRegistered) {
      if (target.startsWith('07') && target.length == 10) {
        setState(() {
          _status = 'Making call to $target...';
        });
        
        try {
          // Fixed: Correct method call
          await signalingService.makeCall(target);
          
          // Navigate to call screen
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CallScreen(
                  signalingService: signalingService,
                  isCaller: true,
                  targetPhoneNumber: target,
                ),
              ),
            ).then((_) {
              // Reset call status when returning
              if (mounted) {
                setState(() {
                  _status = 'Call ended';
                });
              }
            });
          }
        } catch (e) {
          _showError('Failed to make call: $e');
        }
      } else {
        _showError('Please enter a valid target phone number (07xxxxxxxx)');
      }
    } else if (!_isRegistered) {
      _showError('Please register your phone number first');
    } else {
      _showError('Please enter target phone number');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Video Call'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App logo/title
            const Icon(
              Icons.video_call,
              size: 80,
              color: Colors.teal,
            ),
            const SizedBox(height: 20),
            const Text(
              'Welcome to Video Call',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            const SizedBox(height: 40),

            // Phone number input
            if (!_isRegistered) ...[
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Your Phone Number',
                  prefixText: '07 ',
                  hintText: '76543210',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  prefixIcon: Icon(Icons.phone, color: Colors.teal),
                ),
                onChanged: (value) {
                  // Auto-format: add '07' prefix if user types 8 digits
                  if (value.length == 8 && !_phoneController.text.startsWith('07')) {
                    _phoneController.text = '07$value';
                    _phoneController.selection = TextSelection.fromPosition(
                      TextPosition(offset: _phoneController.text.length),
                    );
                  }
                },
              ),
              const SizedBox(height: 20),

              // Register button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _join,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: const Text(
                    'Register',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ] else ...[
              // Registered state
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.teal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.teal.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.teal, size: 30),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Registered Successfully!',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.teal,
                            ),
                          ),
                          Text(
                            _phoneController.text,
                            style: const TextStyle(fontSize: 14, color: Colors.teal),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Target phone number input
              TextField(
                controller: _targetPhoneController,
                keyboardType: TextInputType.phone,
                enabled: _isRegistered,
                decoration: const InputDecoration(
                  labelText: 'Call to Phone Number',
                  prefixText: '07 ',
                  hintText: 'Enter number to call',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  prefixIcon: Icon(Icons.phone, color: Colors.teal),
                ),
                onChanged: (value) {
                  if (value.length == 8 && !_targetPhoneController.text.startsWith('07')) {
                    _targetPhoneController.text = '07$value';
                    _targetPhoneController.selection = TextSelection.fromPosition(
                      TextPosition(offset: _targetPhoneController.text.length),
                    );
                  }
                },
              ),
              const SizedBox(height: 20),

              // Call button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isRegistered ? _makeCall : null,
                  icon: const Icon(Icons.video_call, size: 20),
                  label: const Text(
                    'Make Video Call',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 30),

            // Status display
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                children: [
                  Icon(
                    _status.contains('Error') || _status.contains('Failed')
                        ? Icons.error_outline
                        : _status.contains('Registered') || _status.contains('Connected')
                            ? Icons.check_circle
                            : Icons.info_outline,
                    color: _status.contains('Error') || _status.contains('Failed')
                        ? Colors.red
                        : _status.contains('Registered') || _status.contains('Connected')
                            ? Colors.teal
                            : Colors.grey,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _status,
                      style: TextStyle(
                        color: _status.contains('Error') || _status.contains('Failed')
                            ? Colors.red
                            : Colors.grey[700],
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _targetPhoneController.dispose();
    // Don't dispose signalingService here as it's managed by parent
    super.dispose();
  }
}

