import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/presentation/cubits/auth_cubit.dart';

import '../widgets/user_counter.dart';
import '../widgets/achievement_plate.dart';
import '../widgets/official_feed.dart';
import '../widgets/official_post_dialog.dart';
import 'user_management_page.dart'; // THIS IS THE NEW IMPORT

class OfficialUpdatesPage extends StatelessWidget {
  const OfficialUpdatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthCubit>().currentUser;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          "OFFICIAL UPDATES",
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.green[900],
        elevation: 0,
        actions: [
          if (user?.isDC ?? false)
            IconButton(
              icon: const Icon(Icons.people),
              tooltip: 'User Management',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const UserManagementPage(),
                ),
              ),
            ),
          if (user?.isDC ?? false)
            IconButton(
              icon: const Icon(Icons.add_business),
              tooltip: 'Create Announcement',
              onPressed: () => showOfficialPostDialog(context),
            ),
        ],
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            const UserCounter(),
            Container(
              color: Colors.white,
              child: TabBar(
                labelColor: Colors.green[900],
                unselectedLabelColor: Colors.grey,
                indicatorColor: Colors.green[900],
                indicatorWeight: 3,
                tabs: const [
                  Tab(text: "Achievements"),
                  Tab(text: "Announcements"),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // Tab 1: Past Achievements
                  Container(
                    color: Colors.grey[50],
                    child: const SingleChildScrollView(
                      padding: EdgeInsets.only(top: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AchievementPlate(),
                          SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),

                  // Tab 2: Latest Announcements
                  Container(
                    color: Colors.grey[50],
                    child: const SingleChildScrollView(
                      padding: EdgeInsets.only(top: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          OfficialFeed(),
                          SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
