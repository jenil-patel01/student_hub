import 'package:flutter/material.dart';

import '../admin_theme.dart';
import '../widgets/admin_sidebar.dart';
import '../widgets/admin_top_bar.dart';
import 'dashboard_screen.dart';
import 'groups_screen.dart';
import 'posts_screen.dart';
import 'reports_screen.dart';
import 'resources_screen.dart';
import 'settings_screen.dart';
import 'users_screen.dart';

enum AdminSection {
  dashboard('Dashboard', Icons.dashboard_outlined),
  users('Users', Icons.person_outline_rounded),
  groups('Groups', Icons.groups_outlined),
  resources('Resources', Icons.folder_outlined),
  posts('Posts', Icons.article_outlined),
  reports('Reports', Icons.report_gmailerrorred_outlined),
  settings('Settings', Icons.settings_outlined);

  final String label;
  final IconData icon;

  const AdminSection(this.label, this.icon);
}

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  AdminSection _activeSection = AdminSection.dashboard;

  Widget _buildScreen() {
    switch (_activeSection) {
      case AdminSection.dashboard:
        return const DashboardScreen();
      case AdminSection.users:
        return const UsersScreen();
      case AdminSection.groups:
        return const GroupsScreen();
      case AdminSection.resources:
        return const ResourcesScreen();
      case AdminSection.posts:
        return const PostsScreen();
      case AdminSection.reports:
        return const ReportsScreen();
      case AdminSection.settings:
        return const SettingsScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = adminPanelTheme(Theme.of(context));

    return Theme(
      data: theme,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 900;

          return Scaffold(
            key: _scaffoldKey,
            drawer: isMobile
                ? Drawer(
                    child: SafeArea(
                      child: AdminSidebar(
                        activeSection: _activeSection,
                        onSectionSelected: (section) {
                          setState(() => _activeSection = section);
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                  )
                : null,
            body: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFF8FAFC), Color(0xFFEFF6FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    if (!isMobile)
                      Padding(
                        padding: const EdgeInsets.only(right: 14),
                        child: AdminSidebar(
                          activeSection: _activeSection,
                          onSectionSelected: (section) {
                            setState(() => _activeSection = section);
                          },
                        ),
                      ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          isMobile ? 14 : 0,
                          16,
                          16,
                          16,
                        ),
                        child: Column(
                          children: [
                            AdminTopBar(
                              title: _activeSection.label,
                              isMobile: isMobile,
                              onOpenDrawer: () {
                                _scaffoldKey.currentState?.openDrawer();
                              },
                            ),
                            const SizedBox(height: 14),
                            Expanded(child: _buildScreen()),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
