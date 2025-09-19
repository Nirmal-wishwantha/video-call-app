//lib/utils/constants.dart

const String websocketUrl = 'http://localhost:3000'; // Update to cloud URL later
const String appName = 'Video Call App';
const List<Map<String, String>> iceServers = [
  {'urls': 'stun:stun.l.google.com:19302'},
  // Add TURN server for production
  // {'urls': 'turn:your-turn-server.com:3478', 'username': 'user', 'credential': 'pass'},
];