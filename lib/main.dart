import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/providers.dart';
import 'ui/sdui_screen.dart';

void main() {
  runApp(const ProviderScope(child: SDUIApp()));
}

final _router = GoRouter(
  initialLocation: '/home',
  errorBuilder: (context, state) => Scaffold(
    body: Center(child: Text('Rota não encontrada: ${state.uri}')),
  ),
  routes: [
    GoRoute(
      path: '/home',
      builder: (_, __) => const SDUIScreen(screenName: 'home'),
    ),
    GoRoute(
      path: '/extract',
      builder: (_, __) => const SDUIScreen(screenName: 'extract'),
    ),
    GoRoute(
      path: '/transfer',
      builder: (_, __) => const SDUIScreen(screenName: 'transfer'),
    ),
    GoRoute(
      path: '/transfer_confirm',
      builder: (_, state) {
        final contactId = state.uri.queryParameters['contactId'] ?? '';
        final amount = state.uri.queryParameters['amount'] ?? '';
        return SDUIScreen(
          screenName: 'transfer_confirm',
          queryParams: {'contactId': contactId, 'amount': amount},
        );
      },
    ),
    GoRoute(
      path: '/transfer_success',
      builder: (_, __) => const _TransferSuccessRoute(),
    ),
    GoRoute(
      path: '/login',
      builder: (_, __) => const SDUIScreen(screenName: 'login'),
    ),
  ],
);

class _TransferSuccessRoute extends ConsumerWidget {
  const _TransferSuccessRoute();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screen = ref.watch(successScreenProvider);
    if (screen == null) {
      return const Scaffold(
          body: Center(child: Text('Sem dados de sucesso')));
    }
    return SDUIScreen(screenName: 'transfer_success', preloadedScreen: screen);
  }
}

class SDUIApp extends StatelessWidget {
  const SDUIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SDUI Fintech',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1A237E)),
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}
