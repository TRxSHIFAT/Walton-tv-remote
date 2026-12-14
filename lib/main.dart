import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'pages/main_remote_page.dart';
import 'pages/more_controls_page.dart';
import 'services/ir_service.dart';
import 'services/settings_service.dart';
import 'theme/app_colors.dart';
import 'theme/tokens.dart';
import 'widgets/page_dots.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SettingsService().init();
  await IrService().checkIrEmitter();
  runApp(const WaltonRemoteApp());
}

class WaltonRemoteApp extends StatelessWidget {
  const WaltonRemoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = SettingsService();
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MaterialApp(
        title: 'Walton TV Remote',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: settings.themeMode,
        home: const RemoteShell(),
      ),
    );
  }
}

class RemoteShell extends StatefulWidget {
  const RemoteShell({super.key});
  @override
  State<RemoteShell> createState() => _RemoteShellState();
}

class _RemoteShellState extends State<RemoteShell> {
  final PageController _pc = PageController();

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _go(int p) =>
      _pc.animateToPage(p, duration: Motion.page, curve: Motion.smooth);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = RemoteColors.background(isDark);

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: bg,
      systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
    ));

    return Scaffold(
      backgroundColor: bg,
      body: Stack(
        children: [
          // Soft ambient glow behind everything
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.5),
                  radius: 1.1,
                  colors: [
                    isDark ? const Color(0xFF1A1E29) : const Color(0xFFF8FAFD),
                    bg,
                  ],
                ),
              ),
            ),
          ),
          PageView(
            controller: _pc,
            physics: const BouncingScrollPhysics(),
            children: [
              _Parallax(controller: _pc, index: 0, child: const MainRemotePage()),
              _Parallax(controller: _pc, index: 1, child: MoreControlsPage(onBack: () => _go(0))),
            ],
          ),
          // Dots + hint
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: IgnorePointer(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PageDots(controller: _pc, count: 2),
                      const SizedBox(height: 10),
                      _Hint(controller: _pc),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // IR transmit toast (debug-friendly, non-blocking)
          Positioned(
            top: MediaQuery.of(context).padding.top + 2,
            left: 0, right: 0,
            child: IgnorePointer(child: _TxToast()),
          ),
        ],
      ),
    );
  }
}

class _Parallax extends StatelessWidget {
  final PageController controller;
  final int index;
  final Widget child;
  const _Parallax({required this.controller, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (_, child) {
        final page = controller.hasClients ? (controller.page ?? 0.0) : 0.0;
        final d = (page - index).clamp(-1.0, 1.0);
        return Opacity(
          opacity: (1 - d.abs() * 0.7).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(d * 40, 0),
            child: Transform.scale(scale: 1 - d.abs() * 0.04, child: child),
          ),
        );
      },
    );
  }
}

class _Hint extends StatelessWidget {
  final PageController controller;
  const _Hint({required this.controller});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final c = RemoteColors.textSecondary(isDark);
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final page = controller.hasClients ? (controller.page ?? 0.0) : 0.0;
        final first = page < 0.5;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: Row(
            key: ValueKey(first),
            mainAxisSize: MainAxisSize.min,
            children: first
                ? [
                    Text('Swipe for more controls', style: TextStyle(color: c, fontSize: 15)),
                    const SizedBox(width: 6),
                    Icon(Icons.arrow_forward_rounded, color: c, size: 17),
                  ]
                : [
                    Icon(Icons.arrow_back_rounded, color: c, size: 17),
                    const SizedBox(width: 6),
                    Text('Swipe back for main controls', style: TextStyle(color: c, fontSize: 15)),
                  ],
          ),
        );
      },
    );
  }
}

class _TxToast extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ir = IrService();
    return ListenableBuilder(
      listenable: ir,
      builder: (_, __) {
        final show = ir.transmissionState != IrTransmissionState.idle;
        return AnimatedOpacity(
          opacity: show ? 1 : 0,
          duration: const Duration(milliseconds: 150),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(200),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: RemoteColors.connectedGreen.withAlpha(110)),
              ),
              child: Text(
                'IR TX: ${ir.lastSentLabel ?? ''} [${ir.lastSentHex ?? ''}]',
                style: const TextStyle(
                    color: Colors.white, fontSize: 11,
                    fontFamily: 'monospace', fontWeight: FontWeight.bold),
              ),
            ),
          ),
        );
      },
    );
  }
}
