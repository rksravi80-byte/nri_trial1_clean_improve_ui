import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../profile/presentation/pages/user_profile_page.dart';

class UserProfileAvatar extends StatelessWidget {
  final String userId;
  final double radius;
  final bool enableNavigation;

  const UserProfileAvatar({
    super.key,
    required this.userId,
    this.radius = 20,
    this.enableNavigation = true,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _fetchUserProfile(userId),
      builder: (context, snapshot) {
        String? profileUrl;

        if (snapshot.hasData && snapshot.data != null) {
          profileUrl = snapshot.data!['profile_image_url'];
        }

        final avatar = CircleAvatar(
          radius: radius,
          backgroundColor: Colors.grey[200],
          backgroundImage: (profileUrl != null && profileUrl.isNotEmpty)
              ? NetworkImage(
                  "$profileUrl?v=${DateTime.now().millisecondsSinceEpoch}")
              : null,
          child: (profileUrl == null || profileUrl.isEmpty)
              ? Icon(Icons.person, color: Colors.grey, size: radius * 1.2)
              : null,
        );

        if (enableNavigation) {
          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UserProfilePage(uid: userId),
                ),
              );
            },
            borderRadius: BorderRadius.circular(radius),
            child: avatar,
          );
        }

        return avatar;
      },
    );
  }

  Future<Map<String, dynamic>?> _fetchUserProfile(String uid) async {
    try {
      final response = await Supabase.instance.client
          .from('profiles')
          .select('profile_image_url')
          .eq('id', uid)
          .maybeSingle();
      return response;
    } catch (e) {
      debugPrint("Error fetching profile for avatar: $e");
      return null;
    }
  }
}
