final class Room {
  const Room({required this.id, required this.name, required this.inviteCode});

  factory Room.fromMap(Map<String, dynamic> map) {
    return Room(
      id: map['id'] as String,
      name: map['name'] as String,
      inviteCode: map['invite_code'] as String,
    );
  }

  final String id;
  final String name;
  final String inviteCode;
}
