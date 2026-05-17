import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/auth_providers.dart';
import '../../models/app_user.dart';
import '../../services/functions_service.dart';
import '../../services/user_service.dart';

final _usersProvider = StreamProvider<List<AppUser>>(
  (_) => UserService().getAll(),
);

class UserManagementScreen extends ConsumerWidget {
  const UserManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(_usersProvider);
    final currentUser = ref.watch(currentUserProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('Управление пользователями')),
      body: usersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Ошибка: $e')),
        data: (users) {
          if (users.isEmpty) {
            return const Center(
              child: Text('Нет зарегистрированных пользователей'),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final isSelf = user.id == currentUser?.uid;
              final isAdmin = user.role == 'admin';
              final initial = user.displayName.isNotEmpty
                  ? user.displayName[0].toUpperCase()
                  : user.email[0].toUpperCase();

              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor:
                            isAdmin ? Colors.purple : Colors.teal,
                        child: Text(
                          initial,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.displayName.isNotEmpty
                                  ? user.displayName
                                  : user.email,
                              style: Theme.of(context).textTheme.bodyLarge,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              user.email,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: Colors.grey[600]),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (isSelf)
                        Text(
                          isAdmin ? 'Админ' : 'Просмотр',
                          style: TextStyle(
                            color: isAdmin ? Colors.purple : Colors.teal,
                            fontWeight: FontWeight.w500,
                          ),
                        )
                      else
                        _RoleDropdown(user: user),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _RoleDropdown extends ConsumerStatefulWidget {
  const _RoleDropdown({required this.user});

  final AppUser user;

  @override
  ConsumerState<_RoleDropdown> createState() => _RoleDropdownState();
}

class _RoleDropdownState extends ConsumerState<_RoleDropdown> {
  bool _loading = false;

  Future<void> _setRole(String newRole) async {
    if (newRole == widget.user.role) return;
    setState(() => _loading = true);
    try {
      await ref.read(functionsServiceProvider).callSetUserRole(
            targetUid: widget.user.id,
            role: newRole,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              newRole == 'admin'
                  ? '${widget.user.email} назначен администратором'
                  : 'Права администратора отозваны у ${widget.user.email}',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Ошибка: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    final role = ['viewer', 'admin'].contains(widget.user.role)
        ? widget.user.role
        : 'viewer';
    return DropdownButton<String>(
      value: role,
      underline: const SizedBox.shrink(),
      items: const [
        DropdownMenuItem(value: 'viewer', child: Text('Просмотр')),
        DropdownMenuItem(value: 'admin', child: Text('Админ')),
      ],
      onChanged: (v) => v != null ? _setRole(v) : null,
    );
  }
}
