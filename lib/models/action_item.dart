// lib/models/action_item.dart

class ActionItemModel {
  final String id;
  final String title;
  final String description;
  final String actionType; // 'UPLOAD_DOC', 'UPDATE_PROFILE', 'RESOLVE_DEFICIENCY'
  final bool isCompleted;
  final String? targetRoute;

  const ActionItemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.actionType,
    this.isCompleted = false,
    this.targetRoute,
  });

  factory ActionItemModel.fromJson(Map<String, dynamic> json) {
    return ActionItemModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      actionType: json['action_type'] as String? ?? 'UPLOAD_DOC',
      isCompleted: json['is_completed'] as bool? ?? false,
      targetRoute: json['target_route'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'action_type': actionType,
      'is_completed': isCompleted,
      if (targetRoute != null) 'target_route': targetRoute,
    };
  }
}
