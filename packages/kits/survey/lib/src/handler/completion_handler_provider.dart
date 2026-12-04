import 'package:core/core.dart';

import 'completion_handler.dart';
import 'completion_handler_type.dart';

class CompletionHandlerProvider {
  CompletionHandlerProvider(this._factories, this._logger);

  final Map<CompletionHandlerType, CompletionHandler Function()> _factories;
  final Logger _logger;

  CompletionHandler? getCompletionHandler(String? type) {
    return _getHandler(_resolveType(type));
  }

  CompletionHandler? getCloseHandler(String? type) {
    return _getHandler(_resolveType(type));
  }

  CompletionHandler? _getHandler(CompletionHandlerType handlerType) {
    final factory = _factories[handlerType];
    if (factory == null) {
      _logger.w('[CompletionHandlerProvider] Handler not found: ${handlerType.id}');
      return null;
    }
    return factory();
  }

  CompletionHandlerType _resolveType(String? type) {
    return CompletionHandlerType.values.firstWhere(
      (e) => e.id == type,
      orElse: () => CompletionHandlerType.generic,
    );
  }
}
