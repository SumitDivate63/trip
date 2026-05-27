class MemberModel {
  final String id;
  final String name;
  final int index;

  MemberModel({
    required this.id,
    required this.name,
    required this.index,
  });

  factory MemberModel.fromFirestore(Map<String, dynamic> data, String id) {
    return MemberModel(
      id: id,
      name: data['name'] ?? '',
      index: data['index'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'index': index,
    };
  }
}
