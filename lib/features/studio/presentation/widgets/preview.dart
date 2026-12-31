import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/navigation/app_sheet.dart';
import '../../../scanner/data/gallery_reader.dart';
import '../studio_cubit.dart';
import 'qr_painter.dart';

class Preview extends StatelessWidget {
  const Preview(this.state, {required this.onDownload, super.key});
  final StudioState state;
  final VoidCallback onDownload;

  Widget _code(double side) => Container(
    key: const Key("qr-preview"),
    width: side,
    height: side,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: state.design.paper,
      borderRadius: BorderRadius.circular(side * .103),
      boxShadow: [
        BoxShadow(
          color: const Color(0xff45358a).withValues(alpha: .13),
          blurRadius: 26,
          offset: const Offset(0, 10),
        ),
        const BoxShadow(
          color: Color(0x08141138),
          blurRadius: 4,
          offset: Offset(0, 1),
        ),
      ],
    ),
    child: Semantics(
      label: state.sample ? 'Namuna QR kod' : 'QR kod',
      child: RepaintBoundary(
        child: CustomPaint(
          painter: QrPainter(state.matrix!, state.design, photo: state.photo),
        ),
      ),
    ),
  );

  void _expand(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) => _FullPreview(state),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final side = math.min(box.maxHeight - 46, box.maxWidth - 96);
      final warn = state.design.contrast < 3.5;
      final status = warn
          ? 'Kontrast past. Kod rangini to‘qlashtiring.'
          : state.sample
          ? 'Namuna'
          : null;
      if (state.matrix == null || (!state.sample && state.error != null)) {
        return Center(
          child: state.error == null
              ? const CupertinoActivityIndicator()
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    state.error!,
                    style: TextStyle(color: context.colors.error),
                    textAlign: TextAlign.center,
                  ),
                ),
        );
      }
      return Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _Dots(
                context.colors.primary.withValues(
                  alpha: context.dark ? .26 : .18,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: status == null ? 0 : 12),
            child: GestureDetector(
              onTap: () => _expand(context),
              child: _code(side),
            ),
          ),
          Positioned(
            right: 0,
            child: Column(
              children: [
                _tool(
                  context,
                  'Kattalashtirish',
                  CupertinoIcons.arrow_up_left_arrow_down_right,
                  () => _expand(context),
                ),
                const SizedBox(height: 12),
                _tool(
                  context,
                  'PNG saqlash',
                  CupertinoIcons.arrow_down_to_line,
                  onDownload,
                ),
              ],
            ),
          ),
          if (status != null)
            Positioned(
              bottom: 3,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: warn
                          ? context.colors.error
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );

  Widget _tool(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback action,
  ) => Container(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: context.colors.surface,
      boxShadow: context.shadow,
    ),
    child: IconButton(
      tooltip: label,
      iconSize: 17,
      constraints: const BoxConstraints.tightFor(width: 38, height: 38),
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onPressed: action,
      icon: Icon(icon),
    ),
  );
}

class _Dots extends CustomPainter {
  const _Dots(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (double y = 12; y < size.height - 6; y += 15) {
      final fade = (math.min(y, size.height - y) / 58).clamp(0.0, 1.0);
      paint.color = color.withValues(alpha: color.a * fade);
      for (double x = size.width / 2 % 15; x < size.width; x += 15) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dots oldDelegate) => color != oldDelegate.color;
}

class _FullPreview extends StatefulWidget {
  const _FullPreview(this.state);
  final StudioState state;

  @override
  State<_FullPreview> createState() => _FullPreviewState();
}

class _FullPreviewState extends State<_FullPreview> {
  bool _checking = false;
  bool? _matches;
  late final _painter = QrPainter(
    widget.state.matrix!,
    widget.state.design,
    photo: widget.state.photo,
  );

  Future<void> _check() async {
    setState(() => _checking = true);
    bool matches = false;
    try {
      final codes = await GalleryReader.readBytes(await _painter.png());
      matches = codes.any((code) => code.text == widget.state.text);
    } catch (_) {
      matches = false;
    }
    if (mounted) {
      setState(() {
        _checking = false;
        _matches = matches;
      });
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton.filledTonal(
                tooltip: 'Yopish',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(CupertinoIcons.xmark),
              ),
            ),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: CustomPaint(painter: _painter),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (widget.state.canExport)
              if (_matches == null)
                FilledButton(
                  onPressed: _checking ? null : _check,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xff462ba0),
                    disabledBackgroundColor: Colors.white,
                  ),
                  child: _checking
                      ? const CupertinoActivityIndicator(color: Colors.black)
                      : const ActionLabel(
                          CupertinoIcons.checkmark_seal,
                          'O‘qilishini tekshirish',
                        ),
                )
              else
                Text(
                  _matches!
                      ? 'QR kod o‘qildi. Matn asl nusxaga mos.'
                      : 'Kod aniq o‘qilmadi. Rang, shakl yoki rasmni o‘zgartiring.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    ),
  );
}
