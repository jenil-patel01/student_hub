import 'package:flutter/material.dart';

import '../admin_panel/admin_panel.dart';
import '../models/group_model.dart';
import '../screens/add_post_screen.dart';
import '../screens/add_resource_screen.dart';
import '../screens/create_group_screen.dart';
import '../screens/group_detail_screen.dart';
import '../screens/group_chat_screen.dart';
import '../screens/group_list_screen.dart';
import '../screens/login_screen.dart';
import '../screens/main_shell.dart';
import '../screens/post_list_screen.dart';
import '../screens/resource_list_screen.dart';
import '../screens/signup_screen.dart';
import '../screens/splash_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String search = '/search';
  static const String profile = '/profile';
  static const String groupList = '/groups';
  static const String groupDetail = '/group-detail';
  static const String groupChat = '/group-chat';
  static const String createGroup = '/create-group';
  static const String resourceList = '/resources';
  static const String addResource = '/add-resource';
  static const String postList = '/posts';
  static const String addPost = '/add-post';
  static const String adminPanel = '/admin-panel';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;

    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case signup:
        return MaterialPageRoute(builder: (_) => const SignupScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const MainShell());
      case groupList:
        return MaterialPageRoute(builder: (_) => const GroupListScreen());
      case groupDetail:
        if (args is GroupModel) {
          return MaterialPageRoute(
            builder: (_) => GroupDetailScreen(group: args),
          );
        }
        return _errorRoute();
      case groupChat:
        if (args is GroupModel) {
          return MaterialPageRoute(
            builder: (_) => GroupChatScreen(
              groupId: args.id,
              groupName: args.name,
            ),
          );
        }
        if (args is Map) {
          final groupId = args['groupId'] as String?;
          final groupName = args['groupName'] as String?;
          if (groupId != null && groupName != null) {
            return MaterialPageRoute(
              builder: (_) => GroupChatScreen(
                groupId: groupId,
                groupName: groupName,
              ),
            );
          }
        }
        return _errorRoute();
      case createGroup:
        return MaterialPageRoute(builder: (_) => const CreateGroupScreen());
      case resourceList:
        return MaterialPageRoute(
          builder: (_) =>
              ResourceListScreen(group: args is GroupModel ? args : null),
        );
      case addResource:
        return MaterialPageRoute(
          builder: (_) =>
              AddResourceScreen(group: args is GroupModel ? args : null),
        );
      case postList:
        return MaterialPageRoute(
          builder: (_) =>
              PostListScreen(group: args is GroupModel ? args : null),
        );
      case addPost:
        return MaterialPageRoute(
          builder: (_) =>
              AddPostScreen(group: args is GroupModel ? args : null),
        );
      case adminPanel:
        return MaterialPageRoute(builder: (_) => const AdminPanelScreen());
      default:
        return _errorRoute();
    }
  }

  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(
      builder: (_) =>
          const Scaffold(body: Center(child: Text('Route not found'))),
    );
  }
}
