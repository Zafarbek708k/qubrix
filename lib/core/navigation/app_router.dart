import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/presentation/home_shell.dart';
import '../../features/library/presentation/library_page.dart';
import '../../features/scanner/presentation/scanner_page.dart';
import '../../features/studio/presentation/studio_page.dart';

GoRouter createAppRouter() => GoRouter(
  routes: [
    StatefulShellRoute.indexedStack(
      pageBuilder: (context, state, shell) => CupertinoPage<void>(
        key: state.pageKey,
        child: HomeShell(navigationShell: shell),
      ),
      branches: [
        _branch('/', const StudioPage()),
        _branch('/scan', const ScannerPage()),
        _branch('/library', const LibraryPage()),
      ],
    ),
  ],
);

StatefulShellBranch _branch(String path, Widget page) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      pageBuilder: (context, state) =>
          CupertinoPage<void>(key: state.pageKey, child: page),
    ),
  ],
);
