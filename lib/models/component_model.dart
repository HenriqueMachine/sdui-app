import 'action_model.dart';

class ComponentModel {
  final String type;
  final Map<String, dynamic> props;
  final List<ComponentModel> children;
  final List<ActionModel> actions;
  final bool critical;
  final ComponentModel? fallback;

  const ComponentModel({
    required this.type,
    this.props = const {},
    this.children = const [],
    this.actions = const [],
    this.critical = false,
    this.fallback,
  });

  factory ComponentModel.fromJson(Map<String, dynamic> json) => ComponentModel(
        type: json['type'] as String,
        props: (json['props'] as Map<String, dynamic>?) ?? {},
        children: (json['children'] as List<dynamic>?)
                ?.map((e) => ComponentModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        actions: (json['actions'] as List<dynamic>?)
                ?.map((e) => ActionModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        critical: json['critical'] as bool? ?? false,
        fallback: json['fallback'] != null
            ? ComponentModel.fromJson(json['fallback'] as Map<String, dynamic>)
            : null,
      );
}
