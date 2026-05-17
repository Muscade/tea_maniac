class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
    required this.isActive,
    this.unreadProposalCount = 0,
  });

  final String id;
  final String email;
  final String displayName;
  final String role;
  final bool isActive;
  final int unreadProposalCount;

  factory AppUser.fromJson(String id, Map<String, dynamic> json) => AppUser(
        id: id,
        email: (json['email'] as String?) ?? '',
        displayName: (json['displayName'] as String?) ?? '',
        role: (json['role'] as String?) ?? 'viewer',
        isActive: (json['isActive'] as bool?) ?? true,
        unreadProposalCount: (json['unreadProposalCount'] as int?) ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'email': email,
        'displayName': displayName,
        'role': role,
        'isActive': isActive,
        'unreadProposalCount': unreadProposalCount,
      };
}
