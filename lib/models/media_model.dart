import 'package:cloud_firestore/cloud_firestore.dart';

class MediaModel {
  final String id;
  final String mediaUrl;
  final String mediaType; // "image" or "video"
  final String uploadedBy;
  final String uploadedById;
  final DateTime uploadedAt;
  final String? thumbnailUrl;
  final String fileName;

  MediaModel({
    required this.id,
    required this.mediaUrl,
    required this.mediaType,
    required this.uploadedBy,
    required this.uploadedById,
    required this.uploadedAt,
    this.thumbnailUrl,
    required this.fileName,
  });

  factory MediaModel.fromFirestore(Map<String, dynamic> data, String id) {
    return MediaModel(
      id: id,
      mediaUrl: data['mediaUrl'] ?? '',
      mediaType: data['mediaType'] ?? 'image',
      uploadedBy: data['uploadedBy'] ?? 'Unknown',
      uploadedById: data['uploadedById'] ?? '',
      uploadedAt: (data['uploadedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      thumbnailUrl: data['thumbnailUrl'],
      fileName: data['fileName'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'mediaUrl': mediaUrl,
      'mediaType': mediaType,
      'uploadedBy': uploadedBy,
      'uploadedById': uploadedById,
      'uploadedAt': Timestamp.fromDate(uploadedAt),
      'thumbnailUrl': thumbnailUrl,
      'fileName': fileName,
    };
  }
}
