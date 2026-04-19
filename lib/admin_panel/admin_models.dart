class AdminMetric {
  final String title;
  final String value;
  final String trend;

  const AdminMetric({
    required this.title,
    required this.value,
    required this.trend,
  });
}

class RecentActivity {
  final String actor;
  final String action;
  final String timestamp;

  const RecentActivity({
    required this.actor,
    required this.action,
    required this.timestamp,
  });
}

class ManagedUser {
  final String name;
  final String email;
  final String role;
  final String status;

  const ManagedUser({
    required this.name,
    required this.email,
    required this.role,
    required this.status,
  });
}

class ManagedGroup {
  final String name;
  final List<String> tags;
  final int memberCount;

  const ManagedGroup({
    required this.name,
    required this.tags,
    required this.memberCount,
  });
}

class ManagedResource {
  final String title;
  final String type;
  final String uploadedBy;

  const ManagedResource({
    required this.title,
    required this.type,
    required this.uploadedBy,
  });
}

class ManagedPost {
  final String username;
  final String preview;
  final String date;

  const ManagedPost({
    required this.username,
    required this.preview,
    required this.date,
  });
}

class ManagedReport {
  final String kind;
  final String target;
  final String reason;

  const ManagedReport({
    required this.kind,
    required this.target,
    required this.reason,
  });
}
