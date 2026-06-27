class ActionModel {
  final String type;
  final String? to;
  final String? endpoint;
  final String? method;
  final List<String>? fieldKeys;
  final String? toggleKey;
  final String? message;

  const ActionModel({
    required this.type,
    this.to,
    this.endpoint,
    this.method,
    this.fieldKeys,
    this.toggleKey,
    this.message,
  });

  factory ActionModel.fromJson(Map<String, dynamic> json) => ActionModel(
        type: json['type'] as String,
        to: json['to'] as String?,
        endpoint: json['endpoint'] as String?,
        method: json['method'] as String?,
        fieldKeys: (json['fieldKeys'] as List<dynamic>?)?.cast<String>(),
        toggleKey: json['toggleKey'] as String?,
        message: json['message'] as String?,
      );
}
