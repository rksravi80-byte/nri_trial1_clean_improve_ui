import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Removing unused auth_states
import 'package:nri_trial1_clean/features/storage/data/search_repository.dart';

import '../cubit/search_cubit.dart';
import '../cubit/search_state.dart';

// ✅ IMPORT PROFILE PAGE
import '../../../profile/presentation/pages/user_profile_page.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SearchCubit(const SearchRepository()),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchCubit, SearchState>(
      builder: (context, state) {
        final cubit = context.read<SearchCubit>();

        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔍 BIG HEADER
                  const Text(
                    "Search",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Colors.black87,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 🔎 SEARCH BAR
                  TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.search,
                    onChanged: cubit.onQueryChanged,
                    onSubmitted: (query) {
                      cubit.addToHistory(query);
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF5F7FA), // Light official grey
                      hintText: "Search community...",
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      suffixIcon: _controller.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _controller.clear();
                                cubit.clear();
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: Color(0xFF1B5E20), width: 1.5),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // 📜 CONTENT
                  Expanded(
                    child: _buildContent(context, state, cubit),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(
      BuildContext context, SearchState state, SearchCubit cubit) {
    // 1️⃣ SEARCHING (RESULTS)
    if (state.isSearching) {
      if (state.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      if (state.results.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off, size: 60, color: Colors.grey.shade300),
              const SizedBox(height: 10),
              const Text("No community members found",
                  style: TextStyle(color: Colors.grey)),
            ],
          ),
        );
      }

      // Reuse existing or build simpler list
      return ListView.builder(
        itemCount: state.results.length,
        itemBuilder: (context, index) {
          final user = state.results[index];
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: Colors.grey.shade200,
              backgroundImage: (user['profile_image_url'] != null)
                  ? NetworkImage(user['profile_image_url'])
                  : null,
              child: (user['profile_image_url'] == null)
                  ? const Icon(Icons.person, color: Colors.grey)
                  : null,
            ),
            title: Text(
              user['username'] ?? "User",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              user['is_admin'] == true ? "Village Head" : "Citizen",
              style: const TextStyle(fontSize: 12),
            ),
            onTap: () {
              // Add to history on click
              cubit.addToHistory(_controller.text);

              // Navigate
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UserProfilePage(uid: user['id']),
                ),
              );
            },
          );
        },
      );
    }

    // 2️⃣ NOT SEARCHING -> RECENT HISTORY
    if (state.recentSearches.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 60, color: Colors.grey.shade200),
            const SizedBox(height: 10),
            const Text("No recent searches",
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "RECENT SEARCHES",
              style: TextStyle(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 1.0,
              ),
            ),
            GestureDetector(
              onTap: cubit.clearHistory,
              child: Text(
                "Clear All",
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.separated(
            itemCount: state.recentSearches.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final query = state.recentSearches[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading:
                    const Icon(Icons.history, color: Colors.grey, size: 20),
                title: Text(
                  query,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close, size: 18, color: Colors.grey),
                  onPressed: () => cubit.removeHistory(query),
                ),
                onTap: () {
                  _controller.text = query;
                  cubit.onQueryChanged(query);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
