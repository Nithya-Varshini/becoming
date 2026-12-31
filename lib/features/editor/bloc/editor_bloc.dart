import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/media_service.dart';
import '../../../data/models/clip_filter.dart';
import '../../../data/models/entry.dart';
import '../services/editor_service.dart';
import 'trim_rules.dart';

part 'editor_event.dart';
part 'editor_state.dart';

/// Trim, filter and save one clip or photo.
class EditorBloc extends Bloc<EditorEvent, EditorState> {
  EditorBloc(
    this._service, {
    required this.taskId,
    required this.path,
    required DateTime day,
    this.kind = ClipKind.video,
  }) : super(
         EditorState(
           day: day,
           // There is nothing to load or trim for a photo.
           status: kind == ClipKind.photo
               ? EditorStatus.ready
               : EditorStatus.loading,
         ),
       ) {
    on<EditorVideoLoaded>(_onLoaded);
    on<EditorVideoFailed>(
      (_, emit) => emit(state.copyWith(status: EditorStatus.broken)),
    );
    on<EditorStartMoved>(
      (e, emit) => _trim(_rules.moveStart(_range, e.to), emit),
    );
    on<EditorEndMoved>((e, emit) => _trim(_rules.moveEnd(_range, e.to), emit));
    on<EditorRangeMoved>(
      (e, emit) => _trim(_rules.moveAll(_range, e.start), emit),
    );
    on<EditorFilterPicked>((e, emit) {
      if (state.canEdit) emit(state.copyWith(filter: e.filter));
    });
    on<EditorDayPicked>((e, emit) {
      if (state.canEdit) emit(state.copyWith(day: e.day));
    });
    on<_EditorProgressed>(
      (e, emit) => emit(state.copyWith(progress: e.progress)),
    );
    on<EditorSaved>(_onSaved);
  }

  final EditorService _service;
  final String taskId;
  final String path;
  final ClipKind kind;

  TrimRules get _rules => TrimRules(state.length);

  TrimRange get _range => (start: state.start, end: state.end);

  void _trim(TrimRange range, Emitter<EditorState> emit) {
    if (state.canEdit) {
      emit(state.copyWith(start: range.start, end: range.end));
    }
  }

  Future<void> _onLoaded(
    EditorVideoLoaded event,
    Emitter<EditorState> emit,
  ) async {
    final range = TrimRules(event.length).first;
    emit(
      state.copyWith(
        status: EditorStatus.ready,
        length: event.length,
        start: range.start,
        end: range.end,
      ),
    );
    try {
      final strip = await _service.filmStrip(path, event.length);
      emit(state.copyWith(strip: strip));
    } catch (_) {
      // The trim bar also works without pictures.
    }
  }

  Future<void> _onSaved(EditorSaved event, Emitter<EditorState> emit) async {
    if (!state.canEdit) return;
    emit(state.copyWith(status: EditorStatus.saving, progress: 0));
    try {
      final saved = await _service.save(
        taskId: taskId,
        day: state.day,
        path: path,
        kind: kind,
        start: state.start,
        end: state.end,
        length: state.length,
        filter: state.filter,
        onProgress: (p) {
          if (!isClosed) add(_EditorProgressed(p.clamp(0.0, 1.0)));
        },
      );
      emit(state.copyWith(status: EditorStatus.saved, saved: saved));
    } catch (_) {
      emit(state.copyWith(status: EditorStatus.failed));
    }
  }
}
