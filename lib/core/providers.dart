import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/screen_model.dart';
import '../services/sdui_service.dart';

final sduiServiceProvider = Provider<SDUIService>((_) => SDUIService());

class TransferFormState {
  final String? selectedContactId;
  final String amount;

  const TransferFormState({this.selectedContactId, this.amount = ''});

  TransferFormState copyWith({String? selectedContactId, String? amount}) =>
      TransferFormState(
        selectedContactId: selectedContactId ?? this.selectedContactId,
        amount: amount ?? this.amount,
      );
}

class TransferFormNotifier extends Notifier<TransferFormState> {
  @override
  TransferFormState build() => const TransferFormState();

  void selectContact(String contactId) =>
      state = state.copyWith(selectedContactId: contactId);

  void setAmount(String amount) => state = state.copyWith(amount: amount);

  void reset() => state = const TransferFormState();
}

final transferFormProvider =
    NotifierProvider<TransferFormNotifier, TransferFormState>(
        TransferFormNotifier.new);

final successScreenProvider = StateProvider<ScreenModel?>((_) => null);
