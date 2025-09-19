//lib/models/call.dart

enum CallState { idle, calling, ringing, connected, ended }

class Call {
  final String callId;
  final String callerId;
  final String receiverId;
  final CallState state;
  final DateTime createdAt;
  final Duration? duration;

  Call({
    required this.callId,
    required this.callerId,
    required this.receiverId,
    this.state = CallState.idle,
    required this.createdAt,
    this.duration,
  });

  Call copyWith({
    String? callId,
    String? callerId,
    String? receiverId,
    CallState? state,
    DateTime? createdAt,
    Duration? duration,
  }) {
    return Call(
      callId: callId ?? this.callId,
      callerId: callerId ?? this.callerId,
      receiverId: receiverId ?? this.receiverId,
      state: state ?? this.state,
      createdAt: createdAt ?? this.createdAt,
      duration: duration ?? this.duration,
    );
  }
}