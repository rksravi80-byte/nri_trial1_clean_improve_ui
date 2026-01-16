import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/crowd_post.dart';
import '../../../profile/presentation/pages/user_profile_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/presentation/cubits/auth_cubit.dart';
import '../cubits/crowd_cubit.dart';

class CrowdPostHeader extends StatelessWidget {
  final CrowdPost post;

  const CrowdPostHeader({
    super.key,
    required this.post,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: Supabase.instance.client
          .from('profiles')
          .stream(primaryKey: ['id']).eq('id', post.userId),
      builder: (context, snapshot) {
        // Defaults
        String? profileUrl;
        String role = "Village Citizen";

        if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          final user = snapshot.data!.first;
          profileUrl = user['profile_image_url'];

          if (user['is_admin'] == true)
            role = "Village Head";
          else if (user['is_dc'] == true)
            role = "District Collector";
          else
            role = user['user_type'] ?? "Local Hero";
        }

        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => UserProfilePage(uid: post.userId),
              ),
            );
          },
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.grey[200],
              backgroundImage: (profileUrl != null && profileUrl.isNotEmpty)
                  ? NetworkImage(
                      "$profileUrl?v=${DateTime.now().millisecondsSinceEpoch}")
                  : null,
              child: (profileUrl == null || profileUrl.isEmpty)
                  ? const Icon(Icons.person, color: Colors.grey)
                  : null,
            ),
            title: Text(
              post.userName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            subtitle: Text(
              "${DateFormat('d MMM, y').format(post.timestamp)} • $role",
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            trailing: _buildTrailing(context, post),
          ),
        );
      },
    );
  }

  Widget? _buildTrailing(BuildContext context, CrowdPost post) {
    final currentUser = context.read<AuthCubit>().currentUser;
    final isOwner = currentUser != null && currentUser.uid == post.userId;

    if (!isOwner) return null;

    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: Colors.grey),
      onSelected: (value) {
        if (value == 'delete') {
          _confirmDelete(context, post.id);
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline, color: Colors.red, size: 20),
              SizedBox(width: 8),
              Text("Delete", style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, String postId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Post?"),
        content: const Text("This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              context.read<CrowdCubit>().deleteCrowd(postId);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
// Removed generic _ProfileAvatar class as it's now integrated for cleaner logic
