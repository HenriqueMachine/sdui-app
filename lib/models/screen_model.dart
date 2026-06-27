import 'component_model.dart';

class ScreenModel {
  final String screenName;
  final String schemaVersion;
  final String? backBehavior;
  final List<ComponentModel> components;

  const ScreenModel({
    required this.screenName,
    required this.schemaVersion,
    this.backBehavior,
    required this.components,
  });

  factory ScreenModel.fromJson(Map<String, dynamic> json) => ScreenModel(
        screenName: json['screenName'] as String,
        schemaVersion: json['schemaVersion'] as String,
        backBehavior: json['backBehavior'] as String?,
        components: (json['components'] as List<dynamic>)
            .map((e) => ComponentModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
