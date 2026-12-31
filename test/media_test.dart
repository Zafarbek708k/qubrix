import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qubrix/features/studio/data/media_service.dart';
import 'package:qubrix/features/studio/domain/encoder.dart';
import 'package:qubrix/features/studio/domain/design.dart';
import 'package:qubrix/features/studio/presentation/widgets/qr_painter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Native clipboard and gallery receive PNG, share receives the same file',
    () async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final temp = await Directory.systemTemp.createTemp('qubrix-export-');
      const media = MethodChannel('qubrix/media');
      const paths = MethodChannel('plugins.flutter.io/path_provider');
      const share = MethodChannel('dev.fluttercommunity.plus/share');
      addTearDown(() async {
        for (final channel in [media, paths, share]) {
          messenger.setMockMethodCallHandler(channel, null);
        }
        await temp.delete(recursive: true);
      });
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(media, (call) async {
        calls.add(call);
        return true;
      });
      messenger.setMockMethodCallHandler(paths, (call) async => temp.path);
      messenger.setMockMethodCallHandler(share, (call) async {
        calls.add(call);
        return 'test';
      });
      final png = await QrPainter(
        Encoder.encode('salom'),
        const Design(),
      ).png();
      expect(await MediaService.copy(png), isTrue);
      expect(await MediaService.save(png), isTrue);
      await MediaService.sharePng(png, const Rect.fromLTWH(10, 10, 20, 20));
      expect(calls.map((call) => call.method), ['copy', 'save', 'share']);
      expect(calls[0].arguments, png);
      expect(calls[1].arguments, png);
      expect(calls[2].arguments['mimeTypes'], ['image/png']);
      final file = File(calls[2].arguments['paths'].single);
      expect(file.path, endsWith('.png'));
      expect(await file.readAsBytes(), png);
    },
  );
}
