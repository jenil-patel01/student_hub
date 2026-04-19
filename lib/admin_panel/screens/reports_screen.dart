import 'package:flutter/material.dart';

import '../admin_dummy_data.dart';
import '../admin_theme.dart';
import '../widgets/admin_action_button.dart';
import '../widgets/admin_content_card.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        AdminContentCard(
          title: 'Reports',
          child: Column(
            children: [
              for (final report in AdminDummyData.reports)
                Card(
                  color: AdminColors.background,
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: AdminColors.border),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${report.kind}: ${report.target}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(report.reason),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            AdminActionButton(
                              label: 'Review',
                              icon: Icons.visibility_outlined,
                              color: AdminColors.primary,
                              onTap: () {},
                            ),
                            AdminActionButton(
                              label: 'Remove',
                              icon: Icons.delete_outline,
                              color: AdminColors.danger,
                              onTap: () {},
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
