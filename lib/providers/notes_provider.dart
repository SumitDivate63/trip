import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/note_model.dart';
import '../models/member_model.dart';

class NotesProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  Stream<List<MemberModel>> get membersStream => _firestoreService.getMembers();

  Future<void> initializeMembers() async {
    await _firestoreService.initializeMembers([
      'Mark', 'Sarah', 'James', 'Elena', 'Alex', 'Olivia', 'Ethan', 'Sophia', 'Daniel'
    ]);
  }

  Future<void> updateMemberName(String id, String newName) async {
    await _firestoreService.updateMemberName(id, newName);
  }

  Stream<List<NoteModel>> notesStream(String memberId) => 
      _firestoreService.getNotes(memberId);

  Future<void> addNote(String memberId, String userName, String message) async {
    final note = NoteModel(
      id: '',
      memberId: memberId,
      userName: userName,
      message: message,
      timestamp: DateTime.now(),
    );
    await _firestoreService.addNote(note);
  }

  Future<void> updateNote(String id, String message) async {
    await _firestoreService.updateNote(id, message);
  }

  Future<void> deleteNote(String id) async {
    await _firestoreService.deleteNote(id);
  }
}
