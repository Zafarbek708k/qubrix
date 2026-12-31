import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/navigation/app_sheet.dart';
import '../../../core/theme/app_theme.dart';
import '../../scanner/domain/scan_result.dart';
import '../../scanner/presentation/result_sheet.dart';
import '../../studio/domain/design.dart';
import '../../studio/presentation/studio_cubit.dart';
import '../domain/code_repository.dart';
import 'library_cubit.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  String _search = '';
  bool _opening = false;
  @override
  void initState() {
    super.initState();
    final library = context.read<LibraryCubit>();
    if (library.state.codes == null) library.refresh();
  }

  Future<void> _openPrivacy() async {
    final uri = Uri.https(
      'zafarbek708k.github.io',
      '/qubrix/privacy-policy.html',
    );
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Keep the URL available even on devices without a browser.
    }
    if (mounted) notice(context, 'Brauzerda oching — $uri');
  }

  Future<void> _open(SavedCode code) async {
    if (_opening) return;
    FocusScope.of(context).unfocus();
    if (code.design == null) {
      await showResults(context, [
        ScanResult(code.payload, code.format),
      ], saved: true);
      return;
    }
    final studio = context.read<StudioCubit>();
    final library = context.read<LibraryCubit>();
    if (!studio.state.sample &&
        studio.state.text != code.payload &&
        !await confirm(
          context,
          'Saqlangan dizayn ochilsinmi?',
          'Ochish',
          detail: 'Muharrirdagi matn va dizayn almashtiriladi.',
        )) {
      return;
    }
    if (!mounted) return;
    _opening = true;
    try {
      final bytes = code.design!.art == Artwork.image
          ? await library.photo(code.id!)
          : null;
      if (!mounted) return;
      await studio.load(code.payload, code.design!, bytes);
      if (mounted) context.go('/');
    } catch (_) {
      if (mounted) notice(context, 'Dizaynni ochib bo‘lmadi');
    } finally {
      _opening = false;
    }
  }

  Future<void> _remove(SavedCode code) async {
    if (!await confirm(context, 'Bu kod o‘chirilsinmi?', 'O‘chirish') ||
        !mounted) {
      return;
    }
    try {
      await context.read<LibraryCubit>().remove(code.id!);
    } catch (_) {
      if (mounted) notice(context, 'O‘chirib bo‘lmadi');
    }
  }

  String _date(DateTime? time) {
    if (time == null) return '';
    return '${time.day.toString().padLeft(2, "0")}.${time.month.toString().padLeft(2, "0")}.${time.year}';
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: BlocBuilder<LibraryCubit, LibraryState>(
          builder: (context, state) {
            final all = state.codes ?? [];
            final items = all
                .where(
                  (code) => '${code.payload} ${code.format}'
                      .toLowerCase()
                      .contains(_search),
                )
                .toList();
            return CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 12, 18),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Saqlangan',
                            style: TextStyle(
                              fontSize: 31,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Maxfiylik siyosati',
                          onPressed: _openPrivacy,
                          icon: const Icon(CupertinoIcons.lock_shield),
                        ),
                      ],
                    ),
                  ),
                ),
                if (all.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                      child: CupertinoSearchTextField(
                        placeholder: 'Qidirish',
                        backgroundColor: context.colors.surface,
                        onChanged: (value) => setState(
                          () => _search = value.trim().toLowerCase(),
                        ),
                      ),
                    ),
                  ),
                if (items.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(30),
                        child: state.error
                            ? TextButton(
                                onPressed: context.read<LibraryCubit>().refresh,
                                child: const Text('Yuklanmadi. Qayta urinish'),
                              )
                            : state.codes == null
                            ? const CupertinoActivityIndicator()
                            : all.isNotEmpty
                            ? const Text('Kod topilmadi')
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    CupertinoIcons.bookmark,
                                    size: 54,
                                    color: context.colors.primary,
                                  ),
                                  const SizedBox(height: 18),
                                  const Text(
                                    'Hozircha kodlar yo‘q',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Yaratgan yoki o‘qigan kodingizni saqlash uchun xatcho‘p belgisini bosing.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: context.colors.onSurfaceVariant,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  FilledButton(
                                    onPressed: () => context.go('/'),
                                    child: const ActionLabel(
                                      CupertinoIcons.square_pencil,
                                      'QR yaratish',
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  sliver: SliverList.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final code = items[index];
                      final design = code.design;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                          color: context.colors.surface,
                          borderRadius: BorderRadius.circular(20),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            contentPadding: const EdgeInsets.fromLTRB(
                              14,
                              6,
                              5,
                              6,
                            ),
                            onTap: () => _open(code),
                            leading: Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color:
                                    design?.paper ??
                                    context.colors.surfaceContainer,
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(
                                  color: context.colors.outlineVariant,
                                ),
                              ),
                              child: Icon(
                                design == null
                                    ? CupertinoIcons.barcode_viewfinder
                                    : CupertinoIcons.qrcode,
                                size: 26,
                                color: design?.ink ?? context.colors.primary,
                              ),
                            ),
                            title: Text(
                              code.payload,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${design == null ? code.format : "QR dizayn"}   ·   ${_date(code.created)}',
                            ),
                            trailing: IconButton(
                              tooltip: 'O‘chirish',
                              onPressed: () => _remove(code),
                              icon: const Icon(CupertinoIcons.trash, size: 19),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}
