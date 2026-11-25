class TeamMember {
  const TeamMember({
    required this.id,
    required this.email,
    required this.entityIds,
  });

  factory TeamMember.fromJson(Map json) {
    final rawIds = json['entity_ids'] is List
        ? json['entity_ids'] as List
        : const [];
    return TeamMember(
      id: (json['id'] as num).toInt(),
      email: '${json['email'] ?? ''}',
      entityIds: [for (final id in rawIds) (id as num).toInt()],
    );
  }

  final int id;
  final String email;
  final List<int> entityIds;
}
