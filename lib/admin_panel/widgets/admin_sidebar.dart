import 'package:flutter/material.dart';

import '../admin_theme.dart';
import '../screens/admin_panel_screen.dart';

class AdminSidebar extends StatelessWidget {
  final AdminSection activeSection;
  final ValueChanged<AdminSection> onSectionSelected;

  const AdminSidebar({
    super.key,
    required this.activeSection,
    required this.onSectionSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      decoration: const BoxDecoration(
        color: AdminColors.secondary,
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 26),
          const ListTile(
            contentPadding: EdgeInsets.symmetric(horizontal: 20),
            title: Text(
              'Study Hub Admin',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
            subtitle: Text(
              'Control Center',
              style: TextStyle(color: Color(0xFFCBD5E1)),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final section in AdminSection.values)
                  _SidebarItem(
                    section: section,
                    isActive: activeSection == section,
                    onTap: () => onSectionSelected(section),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final AdminSection section;
  final bool isActive;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.section,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: isActive ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(
          section.icon,
          color: isActive ? AdminColors.primary : const Color(0xFFCBD5E1),
        ),
        title: Text(
          section.label,
          style: TextStyle(
            color: isActive ? AdminColors.primary : Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
