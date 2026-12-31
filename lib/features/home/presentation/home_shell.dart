import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart' show Scaffold, Material, InkWell;
import '../../../core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final scan = navigationShell.currentIndex == 1;
    void select(int index) {
      FocusManager.instance.primaryFocus?.unfocus();
      navigationShell.goBranch(index);
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: scan || context.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        extendBody: scan,
        body: navigationShell,
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          top: false,
          child: Center(
            heightFactor: 1,
            child: Container(
              height: 62,
              constraints: const BoxConstraints(maxWidth: 520),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                boxShadow: context.shadow,
              ),
              child: !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS
                  ? _NativeTabBar(
                      index: navigationShell.currentIndex,
                      onTap: select,
                    )
                  : Material(
                      color: context.colors.surface,
                      borderRadius: BorderRadius.circular(32),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Row(
                          children: [
                            for (final (index, item) in const [
                              ('Yaratish', CupertinoIcons.square_pencil),
                              ('Skaner', CupertinoIcons.viewfinder),
                              ('Saqlangan', CupertinoIcons.bookmark),
                            ].indexed)
                              Expanded(
                                child: Builder(
                                  builder: (context) {
                                    final selected =
                                        navigationShell.currentIndex == index;
                                    final color = selected
                                        ? context.colors.primary
                                        : context.colors.onSurfaceVariant;
                                    return Semantics(
                                      selected: selected,
                                      button: true,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(28),
                                        onTap: () => select(index),
                                        child: AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          decoration: BoxDecoration(
                                            color: selected
                                                ? color.withValues(alpha: .11)
                                                : null,
                                            borderRadius: BorderRadius.circular(
                                              28,
                                            ),
                                          ),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                item.$2,
                                                color: color,
                                                size: 22,
                                              ),
                                              const SizedBox(height: 2),
                                              Flexible(
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Text(
                                                    item.$1,
                                                    style: TextStyle(
                                                      color: color,
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NativeTabBar extends StatefulWidget {
  const _NativeTabBar({required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;
  @override
  State<_NativeTabBar> createState() => _NativeTabBarState();
}

class _NativeTabBarState extends State<_NativeTabBar> {
  MethodChannel? channel;
  Map<String, int> get configuration => {
    'index': widget.index,
    'tint': CupertinoTheme.of(context).primaryColor.toARGB32(),
  };

  void sync() {
    channel?.invokeMethod<void>('update', configuration);
  }

  @override
  void didUpdateWidget(_NativeTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) sync();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    sync();
  }

  @override
  void dispose() {
    channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => UiKitView(
    viewType: 'qubrix/liquid_tabs',
    creationParams: configuration,
    creationParamsCodec: const StandardMessageCodec(),
    onPlatformViewCreated: (id) {
      if (!mounted) return;
      channel = MethodChannel('qubrix/liquid_tabs/$id');
      channel!.setMethodCallHandler((call) async {
        if (call.method == 'select' && mounted) {
          widget.onTap(call.arguments as int);
        }
      });
      sync();
    },
  );
}
