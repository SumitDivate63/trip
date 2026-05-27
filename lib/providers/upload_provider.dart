import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloudinary_sdk/cloudinary_sdk.dart';
import 'package:uuid/uuid.dart';
import '../services/cloudinary_service.dart';
import '../services/firestore_service.dart';
import '../models/media_model.dart';

class UploadProvider extends ChangeNotifier {
  final CloudinaryService _cloudinaryService = CloudinaryService();
  final FirestoreService _firestoreService = FirestoreService();
  final ImagePicker _picker = ImagePicker();

  bool _isUploading = false;
  bool get isUploading => _isUploading;

  double _uploadProgress = 0.0;
  double get uploadProgress => _uploadProgress;

  Future<String?> uploadImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isEmpty) return null;

      _isUploading = true;
      _uploadProgress = 0.0;
      notifyListeners();

      int count = 0;
      for (var image in images) {
        final result = await _cloudinaryService.uploadFile(
          file: File(image.path),
          folder: 'trip_images',
          resourceType: CloudinaryResourceType.image,
        );

        final url = result['url'];
        final error = result['error'];

        if (url != null) {
          final media = MediaModel(
            id: const Uuid().v4(),
            mediaUrl: url,
            mediaType: 'image',
            uploadedBy: 'Mark', 
            uploadedById: 'user_1',
            uploadedAt: DateTime.now(),
            fileName: image.name,
          );
          await _firestoreService.saveMedia(media);
        } else {
          return 'Upload failed: $error';
        }
        count++;
        _uploadProgress = count / images.length;
        notifyListeners();
      }
      return 'Successfully uploaded ${images.length} images';
    } catch (e) {
      return 'Error: $e';
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  Future<String?> uploadVideo() async {
    try {
      final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
      if (video == null) return null;

      _isUploading = true;
      _uploadProgress = 0.5;
      notifyListeners();

      final result = await _cloudinaryService.uploadFile(
        file: File(video.path),
        folder: 'trip_videos',
        resourceType: CloudinaryResourceType.video,
      );

      final url = result['url'];
      final error = result['error'];

      if (url != null) {
        final media = MediaModel(
          id: const Uuid().v4(),
          mediaUrl: url,
          mediaType: 'video',
          uploadedBy: 'Mark',
          uploadedById: 'user_1',
          uploadedAt: DateTime.now(),
          thumbnailUrl: _cloudinaryService.getVideoThumbnail(url),
          fileName: video.name,
        );
        await _firestoreService.saveMedia(media);
        return 'Successfully uploaded video';
      } else {
        return 'Upload failed: $error';
      }
    } catch (e) {
      return 'Error: $e';
    } finally {
      _isUploading = false;
      _uploadProgress = 1.0;
      notifyListeners();
    }
  }
}
