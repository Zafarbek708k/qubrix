import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/navigation/app_sheet.dart';
import '../../../core/theme/app_theme.dart';
import '../../library/domain/code_repository.dart';
import '../../library/presentation/library_cubit.dart';
import '../../studio/presentation/studio_cubit.dart';
import '../domain/scan_result.dart';

Future<void> showResults(
  BuildContext context,
  List<ScanResult> codes, {
  bool saved = false,
}) async {
  final chosen = await showModalBottomSheet<ScanResult>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    codes.length == 1
                        ? 'Natija'
                        : '${codes.length} ta kod topildi',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -.7,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Yopish',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(CupertinoIcons.xmark_circle_fill),
                ),
              ],
            ),
            for (final code in codes) _ResultCard(code, saved: saved),
          ],
        ),
      ),
    ),
  );
  if (chosen == null || !context.mounted) return;
  final studio = context.read<StudioCubit>();
  if (!studio.state.sample &&
      studio.state.text != chosen.text &&
      !await confirm(
        context,
        'Matn almashtirilsinmi?',
        'Almashtirish',
        detail: 'Muharrirdagi dizayn saqlanib qoladi.',
      )) {
    return;
  }
  if (!context.mounted) return;
  studio.updateText(chosen.text);
  context.go('/');
}

class _ResultCard extends StatefulWidget {
  const _ResultCard(this.code, {required this.saved});
  final ScanResult code;
  final bool saved;
  @override
  State<_ResultCard> createState() => _ResultCardState();
}

class _ResultCardState extends State<_ResultCard> {
  bool _saved = false;
  String? _message;
  ScanResult get code => widget.code;

  Future<void> _run(Future<void> Function() task, [String? feedback]) async {
    try {
      await task();
      if (mounted) setState(() => _message = feedback);
    } catch (_) {
      if (mounted) setState(() => _message = 'Amal bajarilmadi');
    }
  }

  Future<void> _save() async {
    await context.read<LibraryCubit>().save(
      SavedCode(payload: code.text, format: code.format),
    );
    if (mounted) setState(() => _saved = true);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 8),
    child: Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: context.colors.surfaceContainer,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                code.format,
                style: TextStyle(
                  color: context.colors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              SelectableText(code.text, style: const TextStyle(fontSize: 17)),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () => _run(
                  () => Clipboard.setData(ClipboardData(text: code.text)),
                  'Nusxalandi',
                ),
                child: const ActionLabel(
                  CupertinoIcons.doc_on_doc,
                  'Nusxalash',
                ),
              ),
            ),
            Expanded(
              child: TextButton(
                onPressed: () => _run(() async {
                  await SharePlus.instance.share(
                    ShareParams(
                      text: code.text,
                      sharePositionOrigin: shareOrigin(context),
                    ),
                  );
                }),
                child: const ActionLabel(
                  CupertinoIcons.square_arrow_up,
                  'Ulashish',
                ),
              ),
            ),
            if (!widget.saved)
              IconButton(
                tooltip: 'Saqlash',
                onPressed: _saved ? null : () => _run(_save, 'Saqlandi'),
                icon: Icon(
                  _saved
                      ? CupertinoIcons.bookmark_fill
                      : CupertinoIcons.bookmark,
                ),
              ),
          ],
        ),
        if (_message != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(_message!),
          ),
        Row(
          spacing: 10,
          children: [
            if (code.link != null)
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _run(() async {
                    if (!await launchUrl(
                      code.link!,
                      mode: LaunchMode.externalApplication,
                    )) {
                      throw StateError('Cannot open URL');
                    }
                  }),
                  child: const ActionLabel(CupertinoIcons.link, 'Ochish'),
                ),
              ),
            Expanded(
              child: FilledButton(
                onPressed: () => Navigator.pop(context, code),
                child: const ActionLabel(CupertinoIcons.qrcode, 'QR yaratish'),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
