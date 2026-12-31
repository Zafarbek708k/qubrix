import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr/qr.dart';
import '../domain/design.dart';
import '../domain/encoder.dart';

class StudioState {
  const StudioState(
    this.text,
    this.design,
    this.matrix,
    this.photo,
    this.bytes,
  );
  final String text;
  final Design design;
  final QrImage? matrix;
  final ui.Image? photo;
  final Uint8List? bytes;
  bool get sample => text.trim().isEmpty;
  String? get error => Encoder.validate(text, logo: design.hasLogo);
  bool get canExport => error == null && matrix != null;
}

class StudioCubit extends Cubit<StudioState> {
  StudioCubit() : super(StudioState('', const Design(), _sample, null, null));
  static final _sample = Encoder.encode(Encoder.sample);
  Timer? _debounce;
  int _revision = 0;

  void updateText(String text) {
    if (state.text != text) _set(text, state.design, state.photo, state.bytes);
  }

  void updateDesign(Design design) {
    emit(
      StudioState(state.text, design, state.matrix, state.photo, state.bytes),
    );
  }

  void reset() => _set('', const Design(), null, null);

  Future<void> load(String text, Design design, Uint8List? bytes) async {
    final photo = bytes == null ? null : await _decode(bytes);
    if (isClosed) {
      photo?.dispose();
      return;
    }
    _set(text, design, photo, bytes);
  }

  Future<void> addPhoto(Uint8List bytes) async {
    final photo = await _decode(bytes);
    if (isClosed) {
      photo.dispose();
      return;
    }
    final old = state.photo;
    emit(
      StudioState(
        state.text,
        state.design.copyWith(art: Artwork.image),
        state.matrix,
        photo,
        bytes,
      ),
    );
    old?.dispose();
  }

  static Future<ui.Image> _decode(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  void _set(String text, Design design, ui.Image? photo, Uint8List? bytes) {
    final revision = ++_revision;
    _debounce?.cancel();
    final old = state.photo;
    if (old != photo) old?.dispose();
    final empty = text.trim().isEmpty;
    final valid = Encoder.validate(text, logo: false) == null;
    final deferred = valid && text.length > 120;
    final matrix = empty
        ? _sample
        : valid && !deferred
        ? Encoder.encode(text)
        : null;
    emit(StudioState(text, design, matrix, photo, bytes));
    if (deferred) {
      _debounce = Timer(const Duration(milliseconds: 180), () async {
        final result = await compute(Encoder.encode, text);
        if (!isClosed && revision == _revision) {
          emit(
            StudioState(text, state.design, result, state.photo, state.bytes),
          );
        }
      });
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    state.photo?.dispose();
    return super.close();
  }
}
