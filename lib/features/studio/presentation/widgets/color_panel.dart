import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/design.dart';
import '../studio_cubit.dart';

class ColorPanel extends StatelessWidget {
  const ColorPanel(this.design, {super.key});
  final Design design;
  @override
  Widget build(BuildContext context) {
    final update = context.read<StudioCubit>().updateDesign;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Gradient',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              CupertinoSwitch(
                value: design.gradient,
                onChanged: (value) => update(design.copyWith(gradient: value)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            spacing: 8,
            children: [
              _color(
                context,
                'Kod',
                design.ink,
                (color) => update(design.copyWith(ink: color)),
              ),
              if (design.gradient)
                _color(
                  context,
                  'Ikkinchi',
                  design.end,
                  (color) => update(design.copyWith(end: color)),
                ),
              _color(
                context,
                'Fon',
                design.paper,
                (color) => update(design.copyWith(paper: color)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _color(
    BuildContext context,
    String label,
    Color color,
    ValueChanged<Color> update,
  ) => Expanded(
    child: OutlinedButton(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 6),
      ),
      onPressed: () async {
        final picked = await showModalBottomSheet<Color>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) => _Picker(label, color),
        );
        if (picked != null && context.mounted) update(picked);
      },
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          children: [
            Container(
              width: 23,
              height: 23,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: context.colors.outlineVariant),
                color: color,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(color: context.colors.onSurface, fontSize: 14),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Picker extends StatefulWidget {
  const _Picker(this.title, this.initial);
  final String title;
  final Color initial;
  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  static const swatches = [
    0xff11111c,
    0xff352580,
    0xff6333da,
    0xff1455c4,
    0xff005964,
    0xff067446,
    0xffa62155,
    0xffb53a11,
    0xffffffff,
    0xfff1eeff,
    0xffffedfb,
    0xffe7f0ff,
    0xffd9f8fb,
    0xffe4fbe5,
    0xffffe5ec,
    0xfffff4de,
  ];
  late HSVColor _hsv = HSVColor.fromColor(widget.initial);
  String get _value =>
      _hsv.toColor().toARGB32().toRadixString(16).substring(2).toUpperCase();
  late final _hex = TextEditingController(text: _value);

  void _update(HSVColor color) {
    setState(() {
      _hsv = color;
      _hex.text = _value;
    });
  }

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        22,
        0,
        22,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${widget.title} rangi',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton(
                onPressed: _hex.text.length == 6
                    ? () => Navigator.pop(context, _hsv.toColor())
                    : null,
                child: const Text('Tayyor'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final row in [swatches.take(8), swatches.skip(8)])
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final item in row)
                  Flexible(
                    child: GestureDetector(
                      onTap: () => _update(HSVColor.fromColor(Color(item))),
                      child: Container(
                        width: 34,
                        height: 34,
                        margin: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(item),
                          border: Border.all(
                            color: context.colors.outlineVariant,
                          ),
                        ),
                        child: item == _hsv.toColor().toARGB32()
                            ? Icon(
                                CupertinoIcons.checkmark,
                                size: 18,
                                color: Color(item).computeLuminance() < .4
                                    ? Colors.white
                                    : Colors.black,
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 16),
          _slider('Tus', _hsv.hue / 360, (v) => _update(_hsv.withHue(v * 360))),
          _slider(
            'To‘yinganlik',
            _hsv.saturation,
            (v) => _update(_hsv.withSaturation(v)),
          ),
          _slider('Yorqinlik', _hsv.value, (v) => _update(_hsv.withValue(v))),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 54,
                  decoration: BoxDecoration(
                    color: _hsv.toColor(),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: context.colors.outlineVariant),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _hex,
                  autocorrect: false,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F]')),
                    LengthLimitingTextInputFormatter(6),
                  ],
                  decoration: const InputDecoration(
                    prefixText: '# ',
                    labelText: 'HEX',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() {
                    if (value.length == 6) {
                      _hsv = HSVColor.fromColor(
                        Color(0xff000000 | int.parse(value, radix: 16)),
                      );
                    }
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _slider(String title, double value, ValueChanged<double> onChanged) =>
      Row(
        children: [
          SizedBox(width: 100, child: Text(title)),
          Expanded(
            child: CupertinoSlider(value: value, onChanged: onChanged),
          ),
        ],
      );
}
