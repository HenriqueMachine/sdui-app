import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/component_model.dart';
import '../registry/component_registry.dart';

class SDUIRenderer {
  static Widget render(
      ComponentModel component, BuildContext context, WidgetRef ref) {
    final builder = ComponentRegistry.get(component.type);

    if (builder == null) {
      if (component.fallback != null) {
        debugPrint(
            'SDUI: unknown component "${component.type}", using fallback');
        return render(component.fallback!, context, ref);
      }
      debugPrint('SDUI: unknown component "${component.type}", skipping');
      return const SizedBox.shrink();
    }

    return builder(component, context, ref);
  }

  static List<Widget> renderAll(
      List<ComponentModel> components, BuildContext context, WidgetRef ref) {
    return components.map((c) => render(c, context, ref)).toList();
  }
}
