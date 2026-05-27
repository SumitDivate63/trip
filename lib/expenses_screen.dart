import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/notes_provider.dart';
import 'models/note_model.dart';
import 'models/member_model.dart';
import 'package:intl/intl.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  String? selectedMemberId;
  String selectedMemberName = 'Mark';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotesProvider>().initializeMembers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF131313),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildSummaryCard(),
              const SizedBox(height: 24),
              _buildMemberSelection(context),
              const SizedBox(height: 24),
              _buildNotesSection(context),
              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'TripNest Expenses',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF00f2ff)),
        ),
        Icon(Icons.notifications_none, color: Color(0xFF00f2ff)),
      ],
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1c1b1b),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('TOTAL EXPENSES', style: TextStyle(fontSize: 12, color: Color(0xFFb9cacb))),
          const SizedBox(height: 8),
          const Text('\$1,240.00', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: const LinearProgressIndicator(
              value: 0.8,
              backgroundColor: Color(0xFF0e0e0e),
              color: Color(0xFF00f2ff),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberSelection(BuildContext context) {
    final notesProvider = context.watch<NotesProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Group Members', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        StreamBuilder<List<MemberModel>>(
          stream: notesProvider.membersStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text('Error loading members: ${snapshot.error}', style: const TextStyle(color: Colors.redAccent, fontSize: 12));
            }
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            final members = snapshot.data!;
            
            // Set initial selection if not set
            if (selectedMemberId == null && members.isNotEmpty) {
              selectedMemberId = members[0].id;
              selectedMemberName = members[0].name;
            }

            return SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: members.length,
                itemBuilder: (context, index) {
                  final member = members[index];
                  final isSelected = member.id == selectedMemberId;
                  return GestureDetector(
                    onTap: () => setState(() {
                      selectedMemberId = member.id;
                      selectedMemberName = member.name;
                    }),
                    onLongPress: () => _showEditMemberDialog(context, member),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: isSelected ? const Color(0xFF00f2ff) : Colors.white12, width: 2),
                            ),
                            child: CircleAvatar(
                              radius: 25,
                              backgroundColor: Colors.grey[800],
                              child: Text(member.name.isNotEmpty ? member.name[0] : '?', style: const TextStyle(color: Colors.white)),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(member.name, style: TextStyle(fontSize: 12, color: isSelected ? const Color(0xFF00f2ff) : Colors.white70)),
                              if (isSelected) const Icon(Icons.edit, size: 10, color: Color(0xFF00f2ff)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  void _showEditMemberDialog(BuildContext context, MemberModel member) {
    final controller = TextEditingController(text: member.name);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1c1b1b),
        title: const Text('Edit Member Name'),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(hintText: 'Enter name...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<NotesProvider>().updateMemberName(member.id, controller.text);
                if (selectedMemberId == member.id) {
                  setState(() {
                    selectedMemberName = controller.text;
                  });
                }
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection(BuildContext context) {
    final notesProvider = context.watch<NotesProvider>();

    if (selectedMemberId == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Notes for $selectedMemberName', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            IconButton(
              onPressed: () => _showAddNoteDialog(context),
              icon: const Icon(Icons.add_circle, color: Color(0xFF00f2ff)),
            ),
          ],
        ),
        StreamBuilder<List<NoteModel>>(
          stream: notesProvider.notesStream(selectedMemberId!),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text('Error loading notes: ${snapshot.error}', style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
              );
            }
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            final notes = snapshot.data!;
            if (notes.isEmpty) return const Padding(padding: EdgeInsets.all(20), child: Text('No personal notes found.'));
            
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                return _buildNoteCard(context, note);
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildNoteCard(BuildContext context, NoteModel note) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1c1b1b),
        borderRadius: BorderRadius.circular(16),
        border: const Border(left: BorderSide(color: Color(0xFF00f2ff), width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(DateFormat('MMM dd, hh:mm a').format(note.timestamp), style: const TextStyle(fontSize: 10, color: Color(0xFFb9cacb))),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, size: 16, color: Colors.white54),
                    onPressed: () => _showEditNoteDialog(context, note),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 16, color: Colors.redAccent),
                    onPressed: () => context.read<NotesProvider>().deleteNote(note.id),
                  ),
                ],
              ),
            ],
          ),
          Text(note.message, style: const TextStyle(fontSize: 14, height: 1.5)),
        ],
      ),
    );
  }

  void _showAddNoteDialog(BuildContext context) {
    if (selectedMemberId == null) return;
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1c1b1b),
        title: Text('Add Note for $selectedMemberName'),
        content: TextField(
          controller: controller, 
          maxLines: 3, 
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Enter note...',
            hintStyle: TextStyle(color: Colors.white24),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<NotesProvider>().addNote(
                  selectedMemberId!, 
                  selectedMemberName, 
                  controller.text
                );
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showEditNoteDialog(BuildContext context, NoteModel note) {
    final controller = TextEditingController(text: note.message);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1c1b1b),
        title: const Text('Edit Note'),
        content: TextField(controller: controller, maxLines: 3, style: const TextStyle(color: Colors.white)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              context.read<NotesProvider>().updateNote(note.id, controller.text);
              Navigator.pop(context);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}
