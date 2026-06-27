import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers.dart';
import '../core/renderer/sdui_renderer.dart';
import '../models/screen_model.dart';

class SDUIScreen extends ConsumerStatefulWidget {
  final String screenName;
  final Map<String, String>? queryParams;
  final ScreenModel? preloadedScreen;

  const SDUIScreen({
    super.key,
    required this.screenName,
    this.queryParams,
    this.preloadedScreen,
  });

  @override
  ConsumerState<SDUIScreen> createState() => _SDUIScreenState();
}

class _SDUIScreenState extends ConsumerState<SDUIScreen> {
  ScreenModel? _screen;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    if (widget.preloadedScreen != null) {
      _screen = widget.preloadedScreen;
      _loading = false;
    } else {
      _fetchScreen();
    }
  }

  Future<void> _fetchScreen() async {
    try {
      final service = ref.read(sduiServiceProvider);
      final screen = await service.fetchScreen(widget.screenName,
          queryParams: widget.queryParams);
      if (mounted) {
        setState(() {
          _screen = screen;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.screenName)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(_error!),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _loading = true;
                    _error = null;
                  });
                  _fetchScreen();
                },
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    final screen = _screen!;
    final backBehavior = screen.backBehavior;

    return PopScope(
      canPop: backBehavior != 'CONFIRM_DISCARD',
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (backBehavior == 'CONFIRM_DISCARD') {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Descartar alterações?'),
              content: const Text('Você tem alterações não salvas.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Não')),
                TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Sim')),
              ],
            ),
          );
          if (confirm == true && context.mounted) Navigator.pop(context);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: SDUIRenderer.renderAll(screen.components, context, ref),
            ),
          ),
        ),
      ),
    );
  }
}
