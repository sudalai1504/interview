import 'dart:io';
import 'package:fget/providers/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'edit_user_page.dart';

class UserListPage extends StatefulWidget {
  const UserListPage({super.key});

  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<UserProvider>().fetchUsers());
  }

  String initials(String name) =>
      name.trim().split(" ").map((e) => e[0]).take(2).join();

  @override
  Widget build(BuildContext context) {
    final p = context.watch<UserProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("Users")),
      body: ListView.builder(
        itemCount: p.users.length,
        itemBuilder: (_, i) {
          final u = p.users[i];

          return ListTile(
            leading: CircleAvatar(
              backgroundImage:
              u.imageFile != null ? FileImage(u.imageFile!) : null,
              child: u.imageFile == null ? Text(initials(u.name)) : null,
            ),
            title: Text(u.name),
            subtitle: Text("${u.email}\n${u.phone}"),
            isThreeLine: true,

            /// ✅ POPUP MENU (NO OVERFLOW)
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditUserPage(user: u),
                    ),
                  );
                } else if (value == 'delete') {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text("Delete User"),
                      content: const Text("Are you sure?"),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("CANCEL"),
                        ),
                        TextButton(
                          onPressed: () {
                            context.read<UserProvider>().deleteUser(u.id);
                            Navigator.pop(context);
                          },
                          child: const Text("DELETE"),
                        ),
                      ],
                    ),
                  );
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 18),
                      SizedBox(width: 8),
                      Text("Edit"),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 18, color: Colors.red),
                      SizedBox(width: 8),
                      Text("Delete"),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
