import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/action_model.dart';
import '../../models/screen_model.dart';
import '../providers.dart';

class SDUIActionDispatcher {
  static Future<void> dispatch(
    ActionModel action,
    BuildContext context,
    WidgetRef ref,
  ) async {
    switch (action.type) {
      case 'NAVIGATE':
        _handleNavigate(action, context, ref);
      case 'SUBMIT':
        await _handleSubmit(action, context, ref);
      case 'LOCAL_TOGGLE':
        break;
      case 'SHOW_TOAST':
        _handleShowToast(action, context);
      case 'CLOSE':
        if (context.canPop()) context.pop();
      default:
        debugPrint('SDUI: unknown action type "${action.type}"');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Ação não suportada: ${action.type}')),
          );
        }
    }
  }

  static void _handleNavigate(
      ActionModel action, BuildContext context, WidgetRef ref) {
    final to = action.to;
    if (to == null) return;

    if (to == 'transfer_confirm') {
      final form = ref.read(transferFormProvider);
      final contactId = form.selectedContactId ?? '';
      final amount = form.amount;
      context.push('/transfer_confirm?contactId=$contactId&amount=$amount');
      return;
    }

    context.push('/$to');
  }

  static Future<void> _handleSubmit(
    ActionModel action,
    BuildContext context,
    WidgetRef ref,
  ) async {
    final form = ref.read(transferFormProvider);
    final service = ref.read(sduiServiceProvider);

    try {
      final result = await service.submitTransfer(
        contactId: form.selectedContactId ?? '',
        amount: form.amount,
      );

      final nextScreenJson = result['nextScreen'] as Map<String, dynamic>;
      final nextScreen = ScreenModel.fromJson(nextScreenJson);
      ref.read(successScreenProvider.notifier).state = nextScreen;
      ref.read(transferFormProvider.notifier).reset();

      if (context.mounted) {
        context.pushReplacement('/transfer_success');
      }
    } catch (e) {
      debugPrint('SDUI: submit failed: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro: $e')),
        );
      }
    }
  }

  static void _handleShowToast(ActionModel action, BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(action.message ?? '')),
    );
  }
}
