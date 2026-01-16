import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nri_trial1_clean/features/home/presentation/pages/official_updates_page.dart';

import '../../../auth/presentation/cubits/auth_cubit.dart';
import '../../../auth/presentation/cubits/auth_states.dart';
import '../../../auth/domain/entities/app_user.dart';

import '../../../crowdfunding/presentation/pages/crowd_feed_page.dart';
import '../../../crowdfunding/presentation/pages/upload_crowd_page.dart';
import '../../../profile/presentation/pages/my_profile_page.dart';
import '../../../search/presentation/pages/search_page.dart';
import '../../presentation/pages/official_updates_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        AppUser? user;
        if (state is Authenticated) {
          user = state.user;
        }

        if (user == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final List<Widget> pages = [
          const CrowdFeedPage(), // 0: Home
          const SearchPage(), // 1: Follow

          const OfficialUpdatesPage(), // 2: Updates
          MyProfilePage(uid: user.uid), // 3: Profile
        ];

        return Scaffold(
          // 📄 BODY
          body: IndexedStack(
            index: _selectedIndex,
            children: pages,
          ),

          // ➕ CENTER FLOATING BUTTON (Only on Home/Feed usually, or always?)
          // Reference shows it always visible in the dock.
          floatingActionButton: FloatingActionButton(
            elevation: 4,
            backgroundColor: const Color(0xFF00C853), // Bright Green
            shape: const CircleBorder(),
            child: const Icon(Icons.add, size: 30, color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const UploadCrowdPage(),
              ),
            ),
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,

          // ⚓ BOTTOM BAR
          bottomNavigationBar: BottomAppBar(
            shape: const CircularNotchedRectangle(),
            notchMargin: 8.0,
            color: Colors.white,
            elevation: 10,
            child: SizedBox(
              height: 60,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // 🏠 HOME
                  _buildNavItem(0, "Home", Icons.home_outlined, Icons.home),

                  // 👥 FOLLOW
                  _buildNavItem(
                      1, "Follow", Icons.people_outline, Icons.people),

                  // ⚪ SPACER FOR FAB
                  const SizedBox(width: 48),

                  // 📢 UPDATES (Clock icon as per ref)
                  _buildNavItem(2, "Updates", Icons.history, Icons.history),

                  // 👤 PROFILE
                  _buildNavItem(
                      3, "Profile", Icons.person_outline, Icons.person),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem(
      int index, String label, IconData icon, IconData activeIcon) {
    final isSelected = _selectedIndex == index;
    return InkWell(
      onTap: () => setState(() => _selectedIndex = index),
      borderRadius: BorderRadius.circular(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSelected ? activeIcon : icon,
            color: isSelected ? const Color(0xFF00C853) : Colors.grey,
            size: 26,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: isSelected ? const Color(0xFF00C853) : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
