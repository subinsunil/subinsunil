import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _groupNameCtrl = TextEditingController();

  Future<void> _createGroup() async {
    final name = _groupNameCtrl.text.trim();
    if (name.isEmpty) return;
    final user = fb_auth.FirebaseAuth.instance.currentUser!;
    final now = DateTime.now();
    final doc = await FirebaseFirestore.instance.collection('groups').add({
      'name': name,
      'createdAt': now.toIso8601String(),
      'ownerId': user.uid,
      'members': [
        {
          'uid': user.uid,
          'displayName': user.displayName ?? 'You',
          'photoURL': user.photoURL,
          'email': user.email,
        },
      ],
    });
    if (!mounted) return;
    context.go('/group/${doc.id}');
  }

  @override
  void dispose() {
    _groupNameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = fb_auth.FirebaseAuth.instance.currentUser!;
    final groupsQuery = FirebaseFirestore.instance
        .collection('groups')
        .where(
          'members',
          arrayContainsAny: [
            {'uid': user.uid},
          ],
        )
        .orderBy('createdAt', descending: true);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your groups'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => fb_auth.FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: groupsQuery.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No groups yet'),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => _showCreateGroupDialog(context),
                    icon: const Icon(Icons.group_add),
                    label: const Text('Create your first group'),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            itemBuilder: (context, index) {
              final data = docs[index].data();
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.group)),
                title: Text(data['name'] ?? 'Group'),
                subtitle: Text(
                  'Created: ${DateFormat.yMMMd().format(DateTime.parse(data['createdAt']))}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go('/group/${docs[index].id}'),
              );
            },
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemCount: docs.length,
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateGroupDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('New Group'),
      ),
    );
  }

  void _showCreateGroupDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Create group'),
          content: TextField(
            controller: _groupNameCtrl,
            decoration: const InputDecoration(labelText: 'Group name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
                _createGroup();
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }
}
