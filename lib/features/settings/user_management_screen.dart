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
            return const Center(child: Text('Нет зарегистрированных пользователей'));
          }
          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final isSelf = user.id == currentUser?.uid;
              final isAdmin = user.role == 'admin';
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      isAdmin ? Colors.purple : Colors.teal,
                  child: Text(
                    user.displayName.isNotEmpty
                        ? user.displayName[0].toUpperCase()
                        : user.email[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(
                  user.displayName.isNotEmpty ? user.displayName : user.email,
                ),
                subtitle: Text(user.email),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Chip(
                      label: Text(isAdmin ? 'Админ' : 'Просмотр'),
                      backgroundColor:
                          isAdmin ? Colors.purple[100] : Colors.teal[100],
                    ),
                    const SizedBox(width: 4),
                    _RoleButton(
                      user: user,
                      isSelf: isSelf,
                      isAdmin: isAdmin,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _RoleButton extends ConsumerStatefulWidget {
  const _RoleButton({
    required this.user,
    required this.isSelf,
    required this.isAdmin,
  });

  final AppUser user;
  final bool isSelf;
  final bool isAdmin;

  @override
  ConsumerState<_RoleButton> createState() => _RoleButtonState();
}

class _RoleButtonState extends ConsumerState<_RoleButton> {
  bool _loading = false;

  Future<void> _toggle() async {
    setState(() => _loading = true);
    try {
      final newRole = widget.isAdmin ? 'viewer' : 'admin';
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isSelf) return const SizedBox.shrink();
    if (_loading) {
      return const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    return TextButton(
      onPressed: _toggle,
      child: Text(widget.isAdmin ? 'Отозвать' : 'Назначить'),
    );
  }
}
