class ManagerDraft {
  const ManagerDraft({
    required this.email,
    required this.password,
    required this.entityIds,
  });

  final String email, password;
  final List<int> entityIds;
}
