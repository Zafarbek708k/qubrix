import 'dart:async';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qubrix/app/qubrix_app.dart';
import 'package:qubrix/core/utils/di.dart';
import 'package:qubrix/features/library/domain/code_repository.dart';
import 'package:qubrix/features/studio/domain/design.dart';
import 'package:qubrix/features/studio/presentation/studio_cubit.dart';
import 'package:qubrix/features/scanner/domain/scan_result.dart';
import 'package:qubrix/features/scanner/presentation/result_sheet.dart';
import 'package:qubrix/features/studio/presentation/studio_page.dart';

class _MemoryCodes implements CodeRepository {
  final saved = <SavedCode>[];
  @override
  Future<void> add(SavedCode code, Uint8List? photo) async {
    saved.add(
      SavedCode(
        id: saved.length + 1,
        payload: code.payload,
        format: code.format,
        design: code.design,
      ),
    );
  }

  @override
  Future<List<SavedCode>> list() async => List.of(saved);
  @override
  Future<Uint8List?> photo(int id) async => null;
  @override
  Future<void> remove(int id) async => saved.removeWhere((e) => e.id == id);
}

Future<void> start(
  WidgetTester tester, [
  Size size = const Size(390, 844),
]) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  configureDependencies();
  await getIt.unregister<CodeRepository>();
  getIt.registerSingleton<CodeRepository>(_MemoryCodes());
  addTearDown(() => getIt.reset());
  await tester.pumpWidget(const QubrixApp());
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

class _Scanner extends MobileScannerPlatform {
  final captures = StreamController<BarcodeCapture>.broadcast();
  bool running = false;
  @override
  Stream<BarcodeCapture> get barcodesStream => captures.stream;
  @override
  Stream<double> get zoomScaleStateStream => const Stream.empty();
  @override
  Stream<TorchState> get torchStateStream => const Stream.empty();
  @override
  Future<MobileScannerViewAttributes> start(StartOptions options) async {
    running = true;
    return const MobileScannerViewAttributes(
      cameraDirection: CameraFacing.back,
      currentTorchMode: TorchState.off,
      size: Size(390, 844),
    );
  }

  @override
  Widget buildCameraView() => const SizedBox.expand();
  @override
  Future<void> stop() async {
    running = false;
  }

  @override
  Future<void> dispose() async {
    running = false;
    await captures.close();
  }
}

void main() {
  testWidgets(
    'Camera stops on tab changes and pauses for one result at a time',
    (tester) async {
      final previous = MobileScannerPlatform.instance;
      final scanner = _Scanner();
      MobileScannerPlatform.instance = scanner;
      addTearDown(() => MobileScannerPlatform.instance = previous);
      await start(tester);
      expect(scanner.running, isFalse);
      await tap(tester, find.text('Skaner'));
      expect(scanner.running, isTrue);
      expect(tester.getSize(find.byKey(const Key('scan-overlay'))).width, 390);
      await tap(tester, find.text('Yaratish'));
      expect(scanner.running, isFalse);
      await tap(tester, find.text('Skaner'));
      expect(scanner.running, isTrue);
      const result = BarcodeCapture(
        barcodes: [Barcode(format: BarcodeFormat.code128, rawValue: '1234567')],
      );
      scanner.captures
        ..add(result)
        ..add(result);
      await tester.pumpAndSettle();
      expect(find.text('Code 128'), findsOneWidget);
      expect(scanner.running, isFalse);
      await tap(tester, find.byTooltip('Yopish'));
      expect(scanner.running, isTrue);
      await tap(tester, find.text('Saqlangan'));
      expect(scanner.running, isFalse);
    },
  );

  testWidgets(
    'Toolbar stays outside all four quiet borders on phone and tablet',
    (tester) async {
      await start(tester);
      for (final size in [
        const Size(320, 568),
        const Size(402, 874),
        const Size(1024, 1366),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        final qr = tester.getRect(find.byKey(const Key('qr-preview')));
        for (final name in ['PNG saqlash', 'Kattalashtirish']) {
          expect(tester.getRect(find.byTooltip(name)).overlaps(qr), isFalse);
        }
      }
    },
  );
  testWidgets('Edit, save, reload and delete a QR design', (tester) async {
    await start(tester);
    final studio = getIt<StudioCubit>();
    expect(find.text('Namuna'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('payload')),
      'https://example.com/path?x=3',
    );
    await tester.pumpAndSettle();
    expect(studio.state.canExport, isTrue);
    await tap(tester, find.byTooltip('Kattalashtirish'));
    expect(find.text('O‘qilishini tekshirish'), findsOneWidget);
    await tap(tester, find.byTooltip('Yopish'));
    await tap(tester, find.text('Nuqta'));
    expect(studio.state.design.shape, ModuleShape.dot);
    await tap(tester, find.text('Shakl'));
    await tap(tester, find.byTooltip('Barg burchak'));
    expect(studio.state.design.eye, EyeShape.leaf);
    await tap(tester, find.text('Rasm'));
    await tap(tester, find.byTooltip('Yurak'));
    expect(studio.state.design.art, Artwork.heart);
    await tap(tester, find.byTooltip('Dizaynni saqlash'));
    studio.reset();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Saqlangan'));
    await tap(tester, find.text('https://example.com/path?x=3'));
    expect(studio.state.design.art, Artwork.heart);
    expect(studio.state.design.eye, EyeShape.leaf);
    await tap(tester, find.text('Saqlangan'));
    await tap(tester, find.byTooltip('O‘chirish'));
    await tap(tester, find.text('O‘chirish'));
    expect(find.text('Hozircha kodlar yo‘q'), findsOneWidget);
  });

  testWidgets('Small layout, color sheet, photo choices, contrast warning', (
    tester,
  ) async {
    await start(tester, const Size(320, 568));
    await tap(tester, find.text('Rang'));
    await tap(tester, find.text('Kod'));
    await tester.enterText(find.byType(TextField).last, 'FFFFFF');
    await tap(tester, find.text('Tayyor'));
    await tester.enterText(find.byKey(const Key('payload')), 'Salom');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Ulashish'));
    expect(find.text('Kontrast past'), findsOneWidget);
    await tap(tester, find.text('Bekor qilish'));
    await tap(tester, find.text('Shakl'));
    await tap(tester, find.byTooltip('Romb'));
    await tap(tester, find.text('Rasm'));
    await tap(tester, find.byTooltip('Yulduz'));
    expect(getIt<StudioCubit>().state.design.art, Artwork.star);
  });

  testWidgets(
    'Multiple results, including exact barcode text, transfer to editor',
    (tester) async {
      await start(tester);
      final future = showResults(
        tester.element(find.byType(StudioPage)),
        const [
          ScanResult('00123456', 'EAN-8'),
          ScanResult('https://example.com', 'QR'),
        ],
      );
      await tester.pumpAndSettle();
      expect(find.text('00123456'), findsOneWidget);
      expect(find.text('Ochish'), findsOneWidget);
      await tap(tester, find.text('QR yaratish').first);
      await future;
      expect(getIt<StudioCubit>().state.text, '00123456');
    },
  );
}
