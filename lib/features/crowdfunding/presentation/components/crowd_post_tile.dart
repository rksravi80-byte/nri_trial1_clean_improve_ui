import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/crowd_post.dart';
import '../cubits/crowd_cubit.dart';
import '../../../auth/presentation/cubits/auth_cubit.dart';
import 'crowd_post_header.dart';
import 'donation_sheet.dart';
import 'comment_sheet.dart';

class CrowdPostTile extends StatelessWidget {
  final CrowdPost crowdPost;

  const CrowdPostTile({
    super.key,
    required this.crowdPost,
  });

  @override
  Widget build(BuildContext context) {
    final currentUser = context.read<AuthCubit>().currentUser;
    final isOfficial = crowdPost.userName.toLowerCase().contains("official") ||
        crowdPost.userName.toLowerCase().contains("dc office");

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 📢 OFFICIAL LABEL
          if (isOfficial)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.campaign,
                      size: 16, color: Color(0xFF2E7D32)),
                  const SizedBox(width: 8),
                  const Text("Official Notice",
                      style: TextStyle(
                          color: Color(0xFF2E7D32),
                          fontSize: 12,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            )
          else
            const SizedBox(height: 12),

          // 👤 Header (Avatar + Name)
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 16), // Aligned with Image (16)
            child: CrowdPostHeader(post: crowdPost),
          ),

          const SizedBox(height: 8),

          // 🎥 MEDIA (Inset & Rounded)
          if (crowdPost.imageUrl.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 1.1, // Slightly taller/square look
                  child: Image.network(
                    crowdPost.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        Container(color: Colors.grey[200]),
                  ),
                ),
              ),
            ),

          // 📝 TITLE / DESCRIPTION
          if (crowdPost.text.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Assuming first few words could be title, but for now just bold text
                  Text(
                    crowdPost.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800, // Bold Title look
                      color: Colors.black87,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),

          // 💰 PROGRESS SECTION (If Target > 0)
          if (crowdPost.targetAmount > 0) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "₹${crowdPost.raisedAmount.toInt()} raised",
                        style: const TextStyle(
                          color: Color(0xFF00C853),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        "₹${crowdPost.targetAmount.toInt()} needed",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (crowdPost.raisedAmount / crowdPost.targetAmount)
                          .clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: Colors.grey[200],
                      color: const Color(0xFF00C853),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 8),

          // ➖ DIVIDER (Optional, reference doesn't clearly show one but good for separation)
          // Divider(height: 1, color: Colors.grey[100]),

          // ❤️ ACTIONS ROW
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // LEFT: Icons
                Row(
                  children: [
                    // Like
                    GestureDetector(
                      onTap: currentUser == null
                          ? null
                          : () => context.read<CrowdCubit>().toggleLike(
                                crowdPost.id,
                                currentUser.uid,
                              ),
                      child: Icon(
                        crowdPost.isLikedBy(currentUser?.uid ?? '')
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: crowdPost.isLikedBy(currentUser?.uid ?? '')
                            ? Colors.red
                            : Colors.grey[600],
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text("${crowdPost.likeCount}",
                        style: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.bold)),

                    const SizedBox(width: 20),

                    // Comment
                    GestureDetector(
                      onTap: () => showCommentSheet(context, crowdPost),
                      child: Icon(Icons.chat_bubble_outline,
                          size: 24, color: Colors.grey[600]),
                    ),
                    const SizedBox(width: 6),
                    StreamBuilder<List<Map<String, dynamic>>>(
                      stream: Supabase.instance.client.from('comments').stream(
                          primaryKey: ['id']).eq('post_id', crowdPost.id),
                      builder: (_, snapshot) {
                        final count =
                            snapshot.hasData ? snapshot.data!.length : 0;
                        return Text(
                          "$count",
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                  ],
                ),

                // RIGHT: Support Button
                if (crowdPost.targetAmount > 0)
                  ElevatedButton.icon(
                    onPressed: () => showDonationSheet(context, crowdPost),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00C853),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    icon: const Icon(Icons.volunteer_activism, size: 18),
                    label: const Text(
                      "Support",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
