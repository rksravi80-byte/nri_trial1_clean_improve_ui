import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/profile_user.dart';

// ✅ NEW SMART MEDIA TILE
import '../../../../components/my_media_grid_tile.dart';

// POSTS
import '../../../crowdfunding/domain/entities/crowd_post.dart';
import '../../../crowdfunding/presentation/pages/post_detail_page.dart';

// FOLLOWERS
import 'follower_list_page.dart';

// CUBIT
import '../cubits/profile_cubit.dart';

class ProfilePageContent extends StatelessWidget {
  final ProfileUser user;
  const ProfilePageContent({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // ================= HEADER SECTION =================
        SliverToBoxAdapter(
          child: Column(
            children: [
              const SizedBox(height: 30),

              // 📷 AVATAR (Centered, Elevated)
              Center(
                child: Container(
                  height: 100,
                  width: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(4), // White rim
                  child: ClipOval(
                    child: Image.network(
                      "${user.profileImageUrl}?v=${DateTime.now().millisecondsSinceEpoch}",
                      height: 92,
                      width: 92,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 92,
                        width: 92,
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.person,
                            size: 50, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // 📝 NAME & ROLE
              Column(
                children: [
                  Text(
                    user.username,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.secondary, // Navy
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.isAdmin ? "Village Head" : "Village Citizen",
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Location Pin
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.location_on,
                          size: 14, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text(
                        "District: Jalandhar",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // ================= FOLLOW STATS =================
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FollowerListPage(
                            uids: user.followers,
                            title: "Followers",
                          ),
                        ),
                      );
                    },
                    child: _buildStatColumn(
                      user.followers.length.toString(),
                      "FOLLOWERS",
                      context,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FollowerListPage(
                            uids: user.following,
                            title: "Following",
                          ),
                        ),
                      );
                    },
                    child: _buildStatColumn(
                      user.following.length.toString(),
                      "FOLLOWING",
                      context,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // ================= BIO =================
              if (user.bio.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 15),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA), // Very light grey/blue
                      borderRadius: BorderRadius.circular(16),
                      // No border, just clean background
                    ),
                    child: Text(
                      user.bio, // user provided bio
                      style: const TextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 30),

              Divider(height: 1, color: Colors.grey.shade200),

              // ================= SECTION TITLE =================
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "My Posts",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ================= POSTS GRID (SLIVER) =================
        _buildFutureSliverGrid(context),
      ],
    );
  }

  Widget _buildFutureSliverGrid(BuildContext context) {
    return FutureBuilder<List<CrowdPost>>(
      future: context.read<ProfileCubit>().fetchUserPosts(user.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 40),
              child: _buildEmptyState("No records available at this time."),
            ),
          );
        }

        final posts = snapshot.data!;

        return SliverPadding(
          padding: const EdgeInsets.all(2),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1.0,
              crossAxisSpacing: 2,
              mainAxisSpacing: 2,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final post = posts[index];
                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PostDetailPage(post: post),
                    ),
                  ),
                  child: Container(
                    color: Colors.grey[200],
                    child: MyMediaGridTile(url: post.imageUrl),
                  ),
                );
              },
              childCount: posts.length,
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    spreadRadius: 5,
                    blurRadius: 10,
                  )
                ]),
            child:
                Icon(Icons.folder_open, size: 40, color: Colors.grey.shade300),
          ),
          const SizedBox(height: 15),
          Text(msg,
              style: TextStyle(
                  color: Colors.grey.shade400, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String count, String label, BuildContext context) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: Colors.black87, // Black numbers
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).primaryColor, // Green labels
          ),
        ),
      ],
    );
  }
}
