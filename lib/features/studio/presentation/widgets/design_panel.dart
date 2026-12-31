import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr/qr.dart';
import '../../../../core/navigation/app_sheet.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/media_service.dart';
import '../../domain/design.dart';
import '../studio_cubit.dart';
import 'color_panel.dart';
import 'qr_painter.dart';

class DesignPanel extends StatelessWidget {
  const DesignPanel({
    required this.state,
    required this.tab,
    required this.onTab,
    super.key,
  });
  final StudioState state;
  final int tab;
  final ValueChanged<int> onTab;
  static const tabs = [
    (CupertinoIcons.square_grid_2x2, 'Uslub'),
    (CupertinoIcons.circle_grid_3x3, 'Shakl'),
    (CupertinoIcons.color_filter, 'Rang'),
    (CupertinoIcons.photo, 'Rasm'),
  ];
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(24),
      boxShadow: context.shadow,
    ),
    padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
    child: Column(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                for (final (index, item) in tabs.indexed)
                  Expanded(
                    child: Semantics(
                      selected: index == tab,
                      button: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onTab(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 170),
                          height: 39,
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            color: tab == index ? context.colors.surface : null,
                            borderRadius: BorderRadius.circular(13),
                            boxShadow: tab == index ? context.shadow : null,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              children: [
                                Icon(
                                  item.$1,
                                  size: 17,
                                  color: tab == index
                                      ? context.colors.primary
                                      : context.colors.onSurfaceVariant,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  item.$2,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: tab == index
                                        ? context.colors.primary
                                        : context.colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 104),
          child: switch (tab) {
            1 => _Shapes(state.design),
            2 => ColorPanel(state.design),
            3 => _ArtPanel(state),
            _ => _Templates(state.design),
          },
        ),
      ],
    ),
  );
}

class _Templates extends StatelessWidget {
  const _Templates(this.design);
  final Design design;
  static final _sample = QrImage(
    QrCode.fromData(data: 'Q', errorCorrectLevel: QrErrorCorrectLevel.H),
  );
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 101,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: [
        for (final item in presets.entries)
          Semantics(
            button: true,
            selected: design.matches(item.value),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => context.read<StudioCubit>().updateDesign(
                design.withPreset(item.value),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 70,
                      height: 70,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: item.value.paper,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(
                          width: design.matches(item.value) ? 2 : 1,
                          color: design.matches(item.value)
                              ? context.colors.primary
                              : context.colors.outlineVariant,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CustomPaint(
                          size: const Size.square(64),
                          painter: QrPainter(_sample, item.value),
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    SizedBox(
                      height: 21,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          item.key,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: design.matches(item.value)
                                ? context.colors.primary
                                : context.colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
    this.size = 40,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final double size;
  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    selected: selected,
    button: true,
    child: Tooltip(
      message: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: (selected
                ? context.colors.primary.withValues(alpha: .08)
                : context.colors.surface),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              width: selected ? 2 : 1,
              color: selected
                  ? context.colors.primary
                  : context.colors.outlineVariant,
            ),
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    ),
  );
}

class _Shapes extends StatelessWidget {
  const _Shapes(this.design);
  final Design design;
  @override
  Widget build(BuildContext context) {
    final update = context.read<StudioCubit>().updateDesign;
    const shapes = ['Silliq', 'Kvadrat', 'Nuqta', 'Tik', 'Yotiq', 'Romb'];
    const eyes = ['Yumaloq', 'Kvadrat', 'Aylana', 'Barg'];
    return Column(
      children: [
        _line(context, 'Kataklar', [
          for (final shape in ModuleShape.values)
            _Choice(
              label: shapes[shape.index],
              selected: shape == design.shape,
              onTap: () => update(design.copyWith(shape: shape)),
              child: Icon(
                [
                  CupertinoIcons.circle_grid_3x3_fill,
                  CupertinoIcons.square_grid_2x2_fill,
                  CupertinoIcons.circle_fill,
                  Icons.view_week_rounded,
                  Icons.view_stream_rounded,
                  Icons.diamond_rounded,
                ][shape.index],
                size: 20,
                color: shape == design.shape
                    ? context.colors.primary
                    : context.colors.onSurface,
              ),
            ),
        ]),
        const SizedBox(height: 8),
        _line(context, 'Burchak', [
          for (final eye in EyeShape.values)
            _Choice(
              label: '${eyes[eye.index]} burchak',
              selected: eye == design.eye,
              onTap: () => update(design.copyWith(eye: eye)),
              child: CustomPaint(
                size: const Size.square(21),
                painter: _EyeIcon(
                  eye,
                  eye == design.eye
                      ? context.colors.primary
                      : context.colors.onSurface,
                ),
              ),
            ),
        ]),
        _SliderRow(
          'Oraliq',
          design.gap,
          (value) => update(design.copyWith(gap: value)),
          max: .20,
        ),
      ],
    );
  }

  Widget _line(BuildContext context, String label, List<Widget> children) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          children: [
            SizedBox(
              width: 73,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(spacing: 5, children: children),
              ),
            ),
          ],
        ),
      );
}

class _EyeIcon extends CustomPainter {
  const _EyeIcon(this.eye, this.color);
  final EyeShape eye;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const rect = Rect.fromLTWH(0, 0, 7, 7);
    canvas.scale(size.width / 7);
    canvas.drawDRRect(
      QrPainter.eyeRect(rect, eye),
      QrPainter.eyeRect(rect.deflate(1), eye, 1),
      paint,
    );
    canvas.drawRRect(QrPainter.eyeRect(rect.deflate(2), eye, 2), paint);
  }

  @override
  bool shouldRepaint(_EyeIcon oldDelegate) =>
      oldDelegate.eye != eye || oldDelegate.color != color;
}

class _SliderRow extends StatelessWidget {
  const _SliderRow(
    this.label,
    this.value,
    this.change, {
    this.min = 0,
    this.max = 1,
  });
  final String label;
  final double value, min, max;
  final ValueChanged<double> change;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
    child: Row(
      children: [
        SizedBox(
          width: 73,
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(
          child: CupertinoSlider(
            min: min,
            max: max,
            value: value,
            onChanged: change,
          ),
        ),
        SizedBox(
          width: 42,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              '${(value * 100).round()}%',
              style: TextStyle(
                color: context.colors.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _ArtPanel extends StatelessWidget {
  const _ArtPanel(this.state);
  final StudioState state;

  Future<void> _pick(BuildContext context) async {
    try {
      final data = await MediaService.pickPhoto();
      if (context.mounted && data != null) {
        await context.read<StudioCubit>().addPhoto(data);
      }
    } catch (_) {
      if (context.mounted) {
        notice(context, 'Rasm ochilmadi. Boshqa rasmni tanlang.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = state.design;
    final update = context.read<StudioCubit>().updateDesign;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: () => _pick(context),
                  icon: const Icon(CupertinoIcons.photo_on_rectangle, size: 19),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      state.photo == null ? 'Rasm tanlash' : 'Almashtirish',
                    ),
                  ),
                ),
              ),
              if (d.art == Artwork.image)
                Flexible(
                  child: CupertinoSlidingSegmentedControl<PhotoMode>(
                    groupValue: d.mode,
                    children: const {
                      PhotoMode.logo: Text('Logo'),
                      PhotoMode.background: Text('Fon'),
                    },
                    onValueChanged: (mode) => update(d.copyWith(mode: mode)),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            spacing: 8,
            children: [
              for (final art in Artwork.values)
                if (art != Artwork.image || state.photo != null)
                  _Choice(
                    label: const [
                      'Rasmsiz',
                      'Surat',
                      'Yurak',
                      'Yulduz',
                      'Chaqmoq',
                      'Qubrix',
                    ][art.index],
                    selected: d.art == art,
                    size: 44,
                    onTap: () => update(d.copyWith(art: art)),
                    child: switch (art) {
                      Artwork.none => const Icon(
                        CupertinoIcons.nosign,
                        size: 21,
                      ),
                      Artwork.image => ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: RawImage(
                          image: state.photo,
                          width: 30,
                          height: 30,
                        ),
                      ),
                      _ => CustomPaint(
                        painter: ArtworkPainter(art, context.colors.primary),
                        size: const Size.square(25),
                      ),
                    },
                  ),
            ],
          ),
        ),
        if (d.hasLogo)
          _SliderRow(
            'O‘lcham',
            d.size,
            (v) => update(d.copyWith(size: v)),
            min: .10,
            max: .20,
          ),
        if (d.art == Artwork.image && !d.hasBackdrop)
          _SliderRow(
            'Radius',
            d.roundness,
            (v) => update(d.copyWith(roundness: v)),
            max: .5,
          ),
        if (d.hasBackdrop)
          _SliderRow(
            'Xiralik',
            d.opacity,
            (v) => update(d.copyWith(opacity: math.min(.32, v))),
            min: .04,
            max: .32,
          ),
      ],
    );
  }
}
