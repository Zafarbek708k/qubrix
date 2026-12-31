import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/code_repository.dart';

class LibraryState {
  const LibraryState([this.codes, this.error = false]);
  final List<SavedCode>? codes;
  final bool error;
}

class LibraryCubit extends Cubit<LibraryState> {
  LibraryCubit(this.repository) : super(const LibraryState());
  final CodeRepository repository;
  Future<void> refresh() async {
    try {
      final codes = await repository.list();
      if (!isClosed) emit(LibraryState(codes));
    } catch (_) {
      if (!isClosed) emit(const LibraryState(null, true));
    }
  }

  Future<void> save(SavedCode code, [Uint8List? photo]) async {
    await repository.add(code, photo);
    await refresh();
  }

  Future<Uint8List?> photo(int id) => repository.photo(id);
  Future<void> remove(int id) async {
    await repository.remove(id);
    await refresh();
  }
}
