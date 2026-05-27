import 'dart:io';
import 'package:cloudinary_sdk/cloudinary_sdk.dart';
import '../cloudinary_config.dart';

class CloudinaryService {
  final _cloudinary = CloudinaryConfig.cloudinary;

  Future<String?> uploadFile({
    required File file,
    required String folder,
    required CloudinaryResourceType resourceType,
  }) async {
    try {
      final response = await _cloudinary.uploadResource(
        CloudinaryUploadResource(
          filePath: file.path,
          folder: folder,
          resourceType: resourceType,
        ),
      );

      if (response.isSuccessful) {
        return response.secureUrl;
      }
      return null;
    } catch (e) {
      print('Cloudinary upload error: $e');
      return null;
    }
  }

  // Thumbnail generation for video is usually handled by Cloudinary by changing the file extension in URL
  String getVideoThumbnail(String videoUrl) {
    return videoUrl.replaceAll('.mp4', '.jpg').replaceAll('.mov', '.jpg');
  }
}
