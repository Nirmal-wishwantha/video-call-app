//lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:video_application/services/permissions_service.dart';
import 'package:video_application/services/signaling_service.dart';
import 'package:video_application/screens/join_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final SignalingService _signalingService = SignalingService();
  bool _isRegistered = false;
  String _status = 'Not connected';
  bool _isCheckingPermissions = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
    _listenToStatus();
  }

  Future<void> _checkPermissions() async {
    setState(() => _isCheckingPermissions = true);
    
    try {
      final hasPermissions = await PermissionsService.hasAllPermissions();
      if (!hasPermissions) {
        final granted = await PermissionsService.requestAllPermissions();
        if (!granted && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Permissions required for video calls')),
          );
        }
      }
      if (mounted) {
        setState(() {
          _status = hasPermissions ? 'Ready to register' : 'Permissions needed';
        });
      }
    } catch (e) {
      print('Permission error: $e');
      if (mounted) setState(() => _status = 'Permission check failed');
    } finally {
      if (mounted) setState(() => _isCheckingPermissions = false);
    }
  }

  void _listenToStatus() {
    _signalingService.statusStream.listen((status) {
      if (mounted) {
        setState(() => _status = status);
        if (status.contains('Registered')) {
          setState(() => _isRegistered = true);
        } else if (status.contains('Error')) {
          setState(() => _isRegistered = false);
        }
      }
    });
  }

  void _register() async {
    final phoneNumber = _phoneController.text.trim();
    if (phoneNumber.isEmpty) {
      _showSnackBar('Please enter phone number', Colors.red);
      return;
    }

    if (!phoneNumber.startsWith('07') || phoneNumber.length != 10) {
      _showSnackBar('Enter valid Sri Lankan number (07xxxxxxxx)', Colors.red);
      return;
    }

    setState(() => _status = 'Registering...');
    try {
      _signalingService.initialize(phoneNumber);
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        setState(() {
          _isRegistered = true;
          _status = 'Registered: $phoneNumber';
        });
        _showSnackBar('Registration successful!', Colors.green);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _status = 'Registration failed: $e');
        _showSnackBar('Registration failed: $e', Colors.red);
      }
    }
  }

  void _makeCall() {
    if (!_isRegistered) {
      _showSnackBar('Please register first', Colors.orange);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => JoinScreen(signalingService: _signalingService),
      ),
    ).then((_) {
      if (mounted) setState(() => _status = _isRegistered ? 'Ready for next call' : 'Not registered');
    });
  }

  void _showContacts() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => JoinScreen(signalingService: _signalingService),
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: color),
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
        actions: [
          IconButton(
            icon: const Icon(Icons.contacts),
            tooltip: 'Make a Call',
            onPressed: _showContacts, // ✅ Fixed navigation
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.teal.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.video_call, size: 80, color: Colors.teal),
            ),
            const SizedBox(height: 20),
            Text(
              _isRegistered ? 'Welcome Back!' : 'Get Started',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _isRegistered ? 'Ready to make calls' : 'Enter your phone number',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 40),

            if (!_isRegistered) ...[
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                enabled: !_isCheckingPermissions,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  prefixText: '07 ',
                  hintText: '76543210',
                  prefixIcon: const Icon(Icons.phone, color: Colors.teal),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                    borderSide: BorderSide(color: Colors.teal, width: 2),
                  ),
                ),
                onChanged: (value) {
                  final cleanValue = value.replaceAll(RegExp(r'[^\d]'), '');
                  if (cleanValue.length == 8 && !_phoneController.text.startsWith('07')) {
                    _phoneController.text = '07$cleanValue';
                    _phoneController.selection = TextSelection.fromPosition(
                      TextPosition(offset: _phoneController.text.length),
                    );
                  }
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isCheckingPermissions ? null : _register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isCheckingPermissions
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Register', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.teal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.teal.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.teal, size: 60),
                    const SizedBox(height: 12),
                    Text('Registered Successfully!', 
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal)),
                    const SizedBox(height: 4),
                    Text(_phoneController.text, 
                      style: const TextStyle(fontSize: 16, color: Colors.teal, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton.icon(
                  onPressed: _makeCall,
                  icon: const Icon(Icons.video_call, size: 24),
                  label: const Text('Make a Video Call', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 3,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 40),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _status.contains('Error') ? Colors.red.withOpacity(0.1) : 
                       _status.contains('Registered') ? Colors.green.withOpacity(0.1) : 
                       Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _status.contains('Error') ? Colors.red : 
                                  _status.contains('Registered') ? Colors.green : 
                                  Colors.grey),
              ),
              child: Row(
                children: [
                  Icon(
                    _status.contains('Error') ? Icons.error_outline : 
                    _status.contains('Registered') ? Icons.check_circle : 
                    Icons.info_outline,
                    color: _status.contains('Error') ? Colors.red : 
                           _status.contains('Registered') ? Colors.green : 
                           Colors.grey,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(_status, style: const TextStyle(fontSize: 14))),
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
    _signalingService.dispose();
    super.dispose();
  }
}