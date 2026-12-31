import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/navigation/app_sheet.dart';
import '../../studio/data/media_service.dart';
import '../domain/scan_result.dart';
import '../data/gallery_reader.dart';
import 'result_sheet.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});
  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> with WidgetsBindingObserver {
  final _camera = MobileScannerController(
    autoStart: false,
    cameraResolution: const Size(1920, 1080),
  );
  bool _visible = false;
  bool _foreground = true;
  bool _busy = false;
  bool _analyzing = false;
  Future<void> _pending = Future.value();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // GoRouter disables tickers in the inactive branches of the indexed stack.
    final active = TickerMode.valuesOf(context).enabled;
    if (_visible != active) {
      _visible = active;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _sync();
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _sync();
  }

  bool get _active => _visible && _foreground && !_busy;
  // Serialize transitions, including when a permission prompt interrupts start.
  Future<void> _sync() => _pending = _pending.then((_) async {
    if (!mounted) return;
    try {
      if (_active) {
        if (!_camera.value.isRunning) await _camera.start();
      } else if (_camera.value.isRunning) {
        await _camera.stop();
      }
    } catch (_) {
      if (mounted && _visible) {
        notice(context, 'Kamerani ishga tushirib bo‘lmadi');
      }
    }
  });

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_pending.whenComplete(_camera.dispose));
    super.dispose();
  }

  void _detect(BarcodeCapture capture) {
    if (!_active) return;
    final codes = ScanResult.decode(capture.barcodes);
    if (codes.isNotEmpty) _read(codes);
  }

  Future<void> _read([List<ScanResult>? codes]) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _sync();
      if (!mounted || !_visible) return;
      if (codes == null) {
        final photo = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          requestFullMetadata: false,
        );
        if (photo == null || !mounted) return;
        setState(() => _analyzing = true);
        codes = await GalleryReader.read(_camera, photo.path);
        if (mounted) setState(() => _analyzing = false);
      }
      if (!mounted || !_visible) return;
      if (codes.isEmpty) {
        notice(context, 'Rasmda QR yoki shtrix-kod topilmadi');
      } else {
        HapticFeedback.mediumImpact();
        await showResults(context, codes);
      }
    } catch (_) {
      if (mounted) notice(context, 'Kod o‘qilmadi. Boshqa rasmni tanlang.');
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _analyzing = false;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _sync();
        });
      }
    }
  }

  Future<void> _control(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      if (mounted) notice(context, 'Bu funksiyani ishga tushirib bo‘lmadi');
    }
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xff11101e),
    child: Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: _camera,
          onDetect: _detect,
          tapToFocus: true,
          overlayBuilder: (_, box) => CustomPaint(
            key: const Key("scan-overlay"),
            size: box.biggest,
            painter: _Frame(),
          ),
          placeholderBuilder: (_) => const Center(
            child: CupertinoActivityIndicator(color: Colors.white),
          ),
          errorBuilder: (_, error) {
            final denied =
                error.errorCode == MobileScannerErrorCode.permissionDenied;
            return SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 70,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        CupertinoIcons.camera,
                        color: Colors.white,
                        size: 48,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        denied
                            ? 'Kameradan foydalanish uchun sozlamalarda ruxsat bering.'
                            : 'Kamera ishlamayapti. Rasmdan kod o‘qishingiz mumkin.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      TextButton(
                        onPressed: denied
                            ? () => _control(MediaService.settings)
                            : _sync,
                        child: Text(
                          denied ? 'Sozlamalarni ochish' : 'Qayta urinish',
                          style: const TextStyle(color: Color(0xffc5b6ff)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        if (_busy)
          ColoredBox(
            color: const Color(0xff171523),
            child: _analyzing
                ? const Center(
                    child: CupertinoActivityIndicator(color: Colors.white),
                  )
                : null,
          ),
        SafeArea(
          minimum: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          child: Column(
            children: [
              const SizedBox(height: 12),
              const Text(
                'Skaner',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.6,
                ),
              ),
              if (MediaQuery.sizeOf(context).height > 520)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'QR yoki shtrix-kodni ramkaga joylang',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 15),
                  ),
                ),
              const Spacer(),
              ValueListenableBuilder(
                valueListenable: _camera,
                builder: (context, value, _) => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (value.isRunning &&
                        value.torchState != TorchState.unavailable)
                      _button(
                        value.torchState == TorchState.on
                            ? CupertinoIcons.bolt_fill
                            : CupertinoIcons.bolt_slash,
                        'Chiroq',
                        () => _control(_camera.toggleTorch),
                      ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xff261654),
                        ),
                        onPressed: _busy ? null : () => _read(),
                        child: const ActionLabel(
                          CupertinoIcons.photo_on_rectangle,
                          'Rasmdan o‘qish',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (value.isRunning && value.availableCameras != 1)
                      _button(
                        CupertinoIcons.camera_rotate,
                        'Kamerani almashtirish',
                        () {
                          _pending = _pending.then((_) async {
                            if (mounted && _active) {
                              await _control(_camera.switchCamera);
                            }
                          });
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _button(IconData icon, String label, VoidCallback onTap) =>
      IconButton.filled(
        style: IconButton.styleFrom(
          backgroundColor: Colors.white24,
          foregroundColor: Colors.white,
          minimumSize: const Size.square(50),
        ),
        onPressed: onTap,
        tooltip: label,
        icon: Icon(icon),
      );
}

class _Frame extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final width = math.min(size.width * .76, 370.0);
    final area = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * .46),
      width: width,
      height: math.min(width, size.height * .45),
    );
    final frame = RRect.fromRectAndRadius(area, const Radius.circular(28));
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addRRect(frame),
      Paint()..color = const Color(0x990e0a1d),
    );
    final line = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (final right in [false, true]) {
      for (final bottom in [false, true]) {
        canvas.save();
        canvas.translate(
          right ? area.right : area.left,
          bottom ? area.bottom : area.top,
        );
        canvas.scale(right ? -1 : 1, bottom ? -1 : 1);
        canvas.drawPath(
          Path()
            ..moveTo(0, 48)
            ..lineTo(0, 28)
            ..arcToPoint(const Offset(28, 0), radius: const Radius.circular(28))
            ..lineTo(48, 0),
          line,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_Frame oldDelegate) => false;
}
