import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/media_model.dart';

class MediaProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  Stream<List<MediaModel>> get imagesStream => _firestoreService.getMedia('image');
  Stream<List<MediaModel>> get videosStream => _firestoreService.getMedia('video');
}
