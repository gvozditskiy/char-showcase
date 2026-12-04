import 'dart:async';
import 'dart:convert';

import 'package:characters_api/characters_api.dart';
import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../constants/fake_character_repository_defaults.dart';
import '../mapper/character_json_mapper.dart';

class FakeCharacterRepository implements CharacterRepository {
  FakeCharacterRepository(
    this._mapper, {
    AssetBundle? bundle,
    Duration fetchDelay = FakeCharacterRepositoryDefaults.fetchDelay,
  }) : _bundle = bundle ?? rootBundle,
       _fetchDelay = fetchDelay;

  static const _assetPath = 'packages/characters_impl/assets/characters/characters.json';

  final CharacterJsonMapper _mapper;
  final AssetBundle _bundle;
  final Duration _fetchDelay;
  final _controller = StreamController<List<CharacterModel>>.broadcast();
  List<CharacterModel>? _all;
  int _createdCount = 0;
  Future<List<CharacterModel>>? _loading;

  @override
  Future<Result<CharacterFeedModel, CharacterError>> fetchCharacterFeed({
    required int limit,
    String? cursor,
  }) async {
    await Future<void>.delayed(_fetchDelay);
    try {
      final all = await _load();
      final created = all.take(_createdCount);
      final base = all.skip(_createdCount).toList();
      final start = int.tryParse(cursor ?? '') ?? 0;
      final end = start + limit;
      final page = base.skip(start).take(limit);
      return Ok(
        CharacterFeedModel(
          characters: List.unmodifiable(cursor == null ? [...created, ...page] : page),
          nextCursor: end < base.length ? end.toString() : null,
        ),
      );
    } on Object {
      return const Err(CharacterError.failed);
    }
  }

  @override
  Future<Result<void, CharacterError>> likeFeedCharacter(String characterId) =>
      _setLike(characterId, liked: true);

  @override
  Future<Result<void, CharacterError>> unlikeFeedCharacter(String characterId) =>
      _setLike(characterId, liked: false);

  @override
  Stream<List<CharacterModel>> watchCharacters() => Stream<List<CharacterModel>>.multi((listener) {
    final updates = _controller.stream.listen(
      listener.add,
      onError: listener.addError,
      onDone: listener.close,
    );
    listener.onCancel = updates.cancel;
    final loaded = _all;
    if (loaded != null) {
      listener.add(loaded);
    } else {
      unawaited(
        _load().then((_) {
          final current = _all;
          if (current != null) listener.add(current);
        }, onError: listener.addError),
      );
    }
  }).distinct(listEquals);

  @override
  Stream<CharacterModel?> watchCharacter(String characterId) => watchCharacters()
      .map((characters) => characters.where((character) => character.id == characterId).firstOrNull)
      .distinct();

  @override
  Future<Result<String, CharacterError>> createCharacterFromGeneration(
    CharacterModel character,
  ) async {
    try {
      final all = await _load();
      final created = character.copyWith(cyoc: true);
      _createdCount++;
      _emit(List.unmodifiable([created, ...all]));
      return Ok(created.id);
    } on Object {
      return const Err(CharacterError.failed);
    }
  }

  Future<List<CharacterModel>> _load() async {
    await (_loading ??= _decode()
        .then((loaded) => _all ??= List.unmodifiable(loaded))
        .onError<Object>((error, stackTrace) {
          _loading = null;
          Error.throwWithStackTrace(error, stackTrace);
        }));
    return _all!;
  }

  Future<List<CharacterModel>> _decode() async {
    final raw = json.decode(await _bundle.loadString(_assetPath)) as List<dynamic>;
    return raw.map((item) => _mapper.toModel(item as Map<String, dynamic>)).toList();
  }

  void _emit(List<CharacterModel> snapshot) {
    _all = snapshot;
    _controller.add(snapshot);
  }

  Future<Result<void, CharacterError>> _setLike(String characterId, {required bool liked}) async {
    try {
      final all = await _load();
      final index = all.indexWhere((character) => character.id == characterId);
      if (index == -1) {
        return const Err(CharacterError.notFound);
      }
      final updated = [...all];
      updated[index] = all[index].copyWith(hasFeedLike: liked);
      _emit(List.unmodifiable(updated));
      return const Ok(null);
    } on Object {
      return const Err(CharacterError.failed);
    }
  }

  Future<void> dispose() => _controller.close();
}
