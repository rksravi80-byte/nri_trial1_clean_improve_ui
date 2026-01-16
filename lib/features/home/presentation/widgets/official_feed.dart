import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nri_trial1_clean/utlis/date_formatter.dart';
import 'package:nri_trial1_clean/components/square_media_box.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/presentation/cubits/auth_cubit.dart';

class OfficialFeed extends StatelessWidget {
  const OfficialFeed({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    // Get current user's isDC status
    final user = context.read<AuthCubit>().currentUser;
    final canDelete = user?.isDC ?? false;

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: supabase
          .from('official_updates')
          .stream(primaryKey: ['id'])
          .order('timestamp', ascending: false)
          .limit(50),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final updates = snapshot.data!;
        if (updates.isEmpty) {
          return const Center(child: Text("No official updates yet."));
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          itemCount: updates.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (_, index) {
            final data = updates[index];
            final hasImage = data['media_url'] != null;

            // Check if "New" (e.g., within last 48 hours)

            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // HEADER: Title + New Badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data['title'] ?? 'Official Update',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E293B), // Dark Slate
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "on ${formatDate(data['timestamp'])}",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (canDelete)
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.redAccent, size: 20),
                            onPressed: () async {
                              if (await _confirmDelete(context)) {
                                await _deleteOfficialPost(data);
                              }
                            },
                          ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // BODY: Image OR Text Description
                    if (hasImage) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SquareMediaBox(
                          url: "${data['media_url']}?v=${data['timestamp']}",
                          type: data['media_type'] ?? 'image',
                        ),
                      ),
                      const SizedBox(height: 12),
                    ] else ...[
                      Text(
                        data['message'] ?? '',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                          height: 1.5,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// ================= CONFIRM DIALOG =================

Future<bool> _confirmDelete(BuildContext context) async {
  return await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Delete post?"),
          content: const Text("This action cannot be undone."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                "Delete",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ) ??
      false;
}

/// ================= DELETE LOGIC =================

Future<void> _deleteOfficialPost(Map<String, dynamic> data) async {
  final supabase = Supabase.instance.client;

  /// 🧹 Delete media from storage
  if (data['media_url'] != null) {
    final uri = Uri.parse(data['media_url']);
    final path = uri.pathSegments
        .skipWhile((e) => e != 'official_media')
        .skip(1)
        .join('/');

    await supabase.storage.from('official_media').remove([path]);
  }

  /// 🗑️ Delete DB row
  await supabase.from('official_updates').delete().eq('id', data['id']);
}
