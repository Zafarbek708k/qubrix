import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/navigation/app_sheet.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/brand.dart';
import '../../library/domain/code_repository.dart';
import '../../library/presentation/library_cubit.dart';
import '../data/media_service.dart';
import '../domain/design.dart';
import 'studio_cubit.dart';
import 'widgets/design_panel.dart';
import 'widgets/preview.dart';
import 'widgets/qr_painter.dart';

enum _Action { copy, share, download, bookmark }

class StudioPage extends StatefulWidget {
  const StudioPage({super.key});
  @override
  State<StudioPage> createState() => _StudioPageState();
}

class _StudioPageState extends State<StudioPage> {
  late final _controller = TextEditingController(
    text: context.read<StudioCubit>().state.text,
  );
  final _focus = FocusNode();
  final _scroll = ScrollController();
  bool _busy = false;
  int _tab = 0;

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    try {
      final value = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
      if (!mounted) return;
      if (value == null || value.trim().isEmpty) {
        notice(context, 'Buferda matn yo‘q');
        return;
      }
      context.read<StudioCubit>().updateText(value);
      _focus.unfocus();
    } catch (_) {
      if (mounted) notice(context, 'Matnni joylab bo‘lmadi');
    }
  }

  Future<void> _reset() async {
    final state = context.read<StudioCubit>().state;
    if ((!state.sample || state.photo != null) &&
        !await confirm(
          context,
          'Yangi QR kod yaratilsinmi?',
          'Yangidan boshlash',
          detail: 'Saqlanmagan matn va dizayn o‘chadi.',
        )) {
      return;
    }
    if (!mounted) return;
    context.read<StudioCubit>().reset();
    setState(() => _tab = 0);
  }

  Future<void> _act(_Action action) async {
    if (_busy) return;
    final state = context.read<StudioCubit>().state;
    if (!state.canExport) {
      notice(context, state.error ?? 'QR kod tayyorlanmoqda');
      if (state.sample) _focus.requestFocus();
      return;
    }
    _focus.unfocus();
    if (action != _Action.bookmark && state.design.contrast < 3.5) {
      final proceed = await confirm(
        context,
        'Kontrast past',
        'Davom etish',
        detail:
            'Bu ranglarda QR kod o‘qilmasligi mumkin. Aniqroq natija uchun to‘q rang va och fon tanlang.',
      );
      if (!mounted) return;
      if (!proceed) {
        setState(() => _tab = 2);
        return;
      }
    }
    final origin = shareOrigin(context);
    setState(() => _busy = true);
    try {
      String? message;
      if (action == _Action.bookmark) {
        await context.read<LibraryCubit>().save(
          SavedCode(payload: state.text, format: 'QR', design: state.design),
          state.design.art == Artwork.image ? state.bytes : null,
        );
        message = 'Saqlangan kodlarga qo‘shildi';
      } else {
        final png = await QrPainter(
          state.matrix!,
          state.design,
          photo: state.photo,
        ).png();
        switch (action) {
          case _Action.copy:
            if (await MediaService.copy(png)) message = 'QR rasm nusxalandi';
          case _Action.share:
            await MediaService.sharePng(png, origin);
          case _Action.download:
            if (await MediaService.save(png)) message = 'PNG rasm saqlandi';
          case _Action.bookmark:
            break;
        }
      }
      if (mounted && message != null) notice(context, message);
    } catch (_) {
      if (mounted) {
        notice(
          context,
          action == _Action.download
              ? 'Saqlab bo‘lmadi. Suratlar uchun ruxsatni tekshiring.'
              : 'Amal bajarilmadi. Qayta urinib ko‘ring.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<StudioCubit, StudioState>(
    listenWhen: (old, next) => old.text != next.text,
    listener: (context, state) {
      if (_controller.text != state.text) {
        _controller.value = TextEditingValue(
          text: state.text,
          selection: TextSelection.collapsed(offset: state.text.length),
        );
        if (_scroll.hasClients) _scroll.jumpTo(0);
      }
    },
    builder: (context, state) => DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: context.dark
              ? const [Color(0xff181627), Color(0xff211a39), Color(0xff121119)]
              : const [Color(0xfff7f7ff), Color(0xffeeebff), Color(0xfff5f5fc)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: LayoutBuilder(
              builder: (context, box) {
                final padding = box.maxWidth < 360 ? 12.0 : 18.0;
                final stage = (box.maxHeight - 400).clamp(
                  224.0,
                  math.min(
                    410.0,
                    math.max(224.0, box.maxWidth - 2 * padding - 34),
                  ),
                );
                return SingleChildScrollView(
                  controller: _scroll,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(padding, 6, padding, 14),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const CustomPaint(
                            painter: BrandPainter(),
                            size: Size.square(35),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Qubrix',
                                style: TextStyle(
                                  fontSize: 29,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1.35,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Yangidan boshlash',
                            icon: const Icon(
                              CupertinoIcons.arrow_counterclockwise,
                            ),
                            onPressed: _reset,
                          ),
                          IconButton.filledTonal(
                            tooltip: 'Dizaynni saqlash',
                            onPressed: () => _act(_Action.bookmark),
                            style: IconButton.styleFrom(
                              backgroundColor: context.colors.surface,
                              foregroundColor: context.colors.primary,
                            ),
                            icon: const Icon(CupertinoIcons.bookmark),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: context.colors.surface,
                          boxShadow: context.shadow,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: TextField(
                          key: const Key('payload'),
                          controller: _controller,
                          focusNode: _focus,
                          maxLines: 3,
                          minLines: 1,
                          autocorrect: false,
                          enableSuggestions: false,
                          smartQuotesType: SmartQuotesType.disabled,
                          smartDashesType: SmartDashesType.disabled,
                          textInputAction: TextInputAction.done,
                          keyboardType: TextInputType.multiline,
                          onTapOutside: (_) => _focus.unfocus(),
                          onChanged: context.read<StudioCubit>().updateText,
                          style: const TextStyle(
                            fontSize: 16,
                            letterSpacing: -.25,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Havola yoki matn kiriting',
                            hintStyle: TextStyle(
                              color: context.colors.onSurfaceVariant,
                              fontSize: 15,
                            ),
                            border: InputBorder.none,
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide(
                                color: context.colors.primary,
                                width: 1.5,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                            prefixIcon: Icon(
                              CupertinoIcons.link,
                              size: 21,
                              color: context.colors.primary,
                            ),
                            suffixIcon: state.text.isEmpty
                                ? IconButton(
                                    tooltip: 'Joylash',
                                    onPressed: _paste,
                                    icon: Icon(
                                      CupertinoIcons.doc_on_clipboard,
                                      color: context.colors.primary,
                                    ),
                                  )
                                : IconButton(
                                    tooltip: 'Tozalash',
                                    onPressed: () => context
                                        .read<StudioCubit>()
                                        .updateText(''),
                                    icon: Icon(
                                      CupertinoIcons.xmark_circle_fill,
                                      color: context.colors.onSurfaceVariant,
                                      size: 18,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        height: stage.toDouble(),
                        child: Preview(
                          state,
                          onDownload: () => _act(_Action.download),
                        ),
                      ),
                      const SizedBox(height: 6),
                      DesignPanel(
                        state: state,
                        tab: _tab,
                        onTab: (i) {
                          _focus.unfocus();
                          setState(() => _tab = i);
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _busy
                                  ? null
                                  : () => _act(_Action.copy),
                              child: const ActionLabel(
                                CupertinoIcons.doc_on_doc,
                                'Nusxalash',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: _busy
                                  ? null
                                  : () => _act(_Action.share),
                              child: _busy
                                  ? const CupertinoActivityIndicator()
                                  : const ActionLabel(
                                      CupertinoIcons.square_arrow_up,
                                      'Ulashish',
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}
