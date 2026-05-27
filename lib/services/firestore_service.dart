import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/media_model.dart';
import '../models/note_model.dart';
import '../models/member_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Members
  Stream<List<MemberModel>> getMembers() {
    return _db
        .collection('members')
        .orderBy('index')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MemberModel.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  Future<void> updateMemberName(String id, String newName) async {
    await _db.collection('members').doc(id).update({'name': newName});
  }

  Future<void> initializeMembers(List<String> defaultNames) async {
    final snapshot = await _db.collection('members').get();
    if (snapshot.docs.isEmpty) {
      for (int i = 0; i < defaultNames.length; i++) {
        await _db.collection('members').add({
          'name': defaultNames[i],
          'index': i,
        });
      }
    }
  }

  // Media
  Stream<List<MediaModel>> getMedia(String type) {
    return _db
        .collection('media')
        .where('mediaType', isEqualTo: type)
        .orderBy('uploadedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MediaModel.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  Future<void> saveMedia(MediaModel media) async {
    await _db.collection('media').add(media.toFirestore());
  }

  // Notes
  Stream<List<NoteModel>> getNotes(String memberId) {
    return _db
        .collection('notes')
        .where('memberId', isEqualTo: memberId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => NoteModel.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  Future<void> addNote(NoteModel note) async {
    await _db.collection('notes').add(note.toFirestore());
  }

  Future<void> updateNote(String id, String message) async {
    await _db.collection('notes').doc(id).update({
      'message': message,
      'timestamp': Timestamp.now(),
    });
  }

  Future<void> deleteNote(String id) async {
    await _db.collection('notes').doc(id).delete();
  }
}
