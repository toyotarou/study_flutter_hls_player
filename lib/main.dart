import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

final GoRouter appRouter = GoRouter(
  routes: <RouteBase>[
    GoRoute(path: '/', builder: (BuildContext context, GoRouterState state) => const TheaterScreen()),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'HLS Player',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red, brightness: Brightness.dark),
      ),
      routerConfig: appRouter,
    );
  }
}

/// 映画館の画面
class TheaterScreen extends HookWidget {
  const TheaterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<bool> isCurtainOpen = useState<bool>(false);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('HLSシアター')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AspectRatio(
              aspectRatio: 16 / 9,
              child: CurtainStage(
                isCurtainOpen: isCurtainOpen.value,
                child: const ColoredBox(
                  color: Colors.white,
                  child: Center(
                    child: Text('ここに動画が映ります', style: TextStyle(color: Colors.black, fontSize: 20)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () => isCurtainOpen.value = !isCurtainOpen.value,
              icon: Icon(isCurtainOpen.value ? Icons.stop : Icons.play_arrow),
              label: Text(isCurtainOpen.value ? '上映終了' : '上映開始'),
            ),
          ],
        ),
      ),
    );
  }
}

/// 左右に開く幕。child が幕の奥に見える
class CurtainStage extends StatelessWidget {
  const CurtainStage({super.key, required this.isCurtainOpen, required this.child});

  final bool isCurtainOpen;
  final Widget child;

  static const Duration curtainDuration = Duration(milliseconds: 1800);

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double curtainWidth = constraints.maxWidth / 2 + 1;
          final double curtainOffset = isCurtainOpen ? -curtainWidth : 0;

          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              child,
              AnimatedPositioned(
                duration: curtainDuration,
                curve: Curves.easeInOut,
                left: curtainOffset,
                top: 0,
                bottom: 0,
                width: curtainWidth,
                child: const CurtainCloth(),
              ),
              AnimatedPositioned(
                duration: curtainDuration,
                curve: Curves.easeInOut,
                right: curtainOffset,
                top: 0,
                bottom: 0,
                width: curtainWidth,
                child: const CurtainCloth(),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// 赤い幕の布（ひだの模様）
class CurtainCloth extends StatelessWidget {
  const CurtainCloth({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          end: Alignment(-0.75, 0),
          colors: <Color>[Color(0xFF5A0000), Color(0xFFC62828), Color(0xFF5A0000)],
          tileMode: TileMode.repeated,
        ),
      ),
    );
  }
}
