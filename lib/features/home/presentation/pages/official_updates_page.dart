import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/presentation/cubits/auth_cubit.dart';

import '../widgets/user_counter.dart';
import '../widgets/achievement_plate.dart';
import '../widgets/official_feed.dart';
import '../widgets/official_post_dialog.dart';

class OfficialUpdatesPage extends StatelessWidget {
  const OfficialUpdatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthCubit>().currentUser;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          "OFFICIAL UPDATES",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.0,
            color: Theme.of(context).colorScheme.primary, // Green text
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent, // Transparent
        foregroundColor: Theme.of(context).colorScheme.primary, // Green icons
        elevation: 0,
        actions: [
          if (user?.isDC ?? false)
            IconButton(
              icon: const Icon(Icons.add_business),
              onPressed: () => showOfficialPostDialog(context),
            ),
        ],
      ),
      body: ListView(
        children: [
          UserCounter(),
          Padding(
            padding: EdgeInsets.only(left: 20, top: 10, bottom: 15),
            child: Text(
              "Past Achievements",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          AchievementPlate(),
          Divider(height: 40),
          Padding(
            padding: EdgeInsets.only(left: 20, bottom: 10),
            child: Text(
              "Latest Announcements",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          OfficialFeed(),
        ],
      ),
    );
  }
}
