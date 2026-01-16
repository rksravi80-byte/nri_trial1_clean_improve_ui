import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../components/crowd_post_tile.dart';
import '../cubits/crowd_cubit.dart';
import '../cubits/crowd_states.dart';

class CrowdFeedPage extends StatefulWidget {
  const CrowdFeedPage({super.key});

  @override
  State<CrowdFeedPage> createState() => _CrowdFeedPageState();
}

class _CrowdFeedPageState extends State<CrowdFeedPage> {
  @override
  void initState() {
    super.initState();
    context.read<CrowdCubit>().fetchAllCrowds();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              title: Text(
                "VILLAGE FEED",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                  color: Theme.of(context).colorScheme.primary, // Green text
                ),
              ),
              centerTitle: true,
              floating: true,
              snap: true,
              backgroundColor:
                  Theme.of(context).scaffoldBackgroundColor, // ✅ Opaque Match
              elevation: 0, // No shadow
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(30),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    "Connecting Roots, Empowering Villages",
                    style: TextStyle(
                      color: Colors.grey.shade700, // Dark grey for visibility
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),
            ),
          ];
        },
        body: _buildFeedList(context),
      ),
    );
  }

  Widget _buildFeedList(BuildContext context) {
    return BlocBuilder<CrowdCubit, CrowdState>(
      builder: (context, state) {
        if (state is CrowdLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is CrowdLoaded) {
          final crowds = state.crowds;
          if (crowds.isEmpty) {
            return const Center(child: Text("No updates available."));
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 10),
            itemCount: crowds.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              return CrowdPostTile(
                crowdPost: crowds[index],
              );
            },
          );
        }

        return const Center(child: Text("Error loading feed"));
      },
    );
  }
}
