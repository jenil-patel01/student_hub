import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../providers/app_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/group_card.dart';
import '../widgets/glass_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final filteredGroups = provider.searchResults;
    final tags = provider.groups.expand((group) => group.tags).toSet().toList()..sort();

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: GlassCard(
              padding: const EdgeInsets.all(8),
              child: TextField(
                controller: _searchController,
                onChanged: provider.setSearchQuery,
                decoration: const InputDecoration(
                  hintText: 'Search groups by name or tag',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
          ),
          if (tags.isNotEmpty) SizedBox(
            height: 46,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              children: tags
                  .map(
                    (tag) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ActionChip(
                        label: Text(tag),
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                        onPressed: () {
                          _searchController.text = tag;
                          provider.setSearchQuery(tag);
                        },
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filteredGroups.isEmpty
                ? Center(
                    child: Text(
                      'No groups matched your search.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filteredGroups.length,
                    itemBuilder: (context, index) {
                      final group = filteredGroups[index];
                      return GroupCard(
                        group: group,
                        actionLabel: 'View',
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.groupDetail,
                          arguments: group,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
