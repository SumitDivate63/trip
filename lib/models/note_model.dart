import 'package:cloud_firestore/cloud_firestore.dart';

class NoteModel {
  final String id;
  final String memberId;
  final String userName; // Keeping for reference or display name at time of posting
  final String message;
  final DateTime timestamp;

  NoteModel({
    required this.id,
    required this.memberId,
    required this.userName,
    required this.message,
    required this.timestamp,
  });

  factory NoteModel.fromFirestore(Map<String, dynamic> data, String id) {
    return NoteModel(
      id: id,
      memberId: data['memberId'] ?? '',
      userName: data['userName'] ?? '',
      message: data['message'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'memberId': memberId,
      'userName': userName,
      'message': message,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}
