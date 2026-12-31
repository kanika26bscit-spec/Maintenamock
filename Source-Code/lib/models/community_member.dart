class CommunityMember {
  final String id;
  final String name;
  final String role;
  final String email;
  final String phone;
  final String unitOrZone;

  const CommunityMember({
    required this.id,
    required this.name,
    required this.role,
    required this.email,
    required this.phone,
    this.unitOrZone = 'General',
  });

  CommunityMember copyWith({
    String? id,
    String? name,
    String? role,
    String? email,
    String? phone,
    String? unitOrZone,
  }) {
    return CommunityMember(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      unitOrZone: unitOrZone ?? this.unitOrZone,
    );
  }
}
