import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_logger.dart';

/// События и ошибки Bloc/Cubit в debug (без шума в release).
class AppBlocObserver extends BlocObserver {
  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);
    if (kDebugMode) {
      AppLogger.d('Bloc created: ${bloc.runtimeType}');
    }
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    if (kDebugMode) {
      AppLogger.d('Bloc closed: ${bloc.runtimeType}');
    }
    super.onClose(bloc);
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    if (kDebugMode) {
      AppLogger.d(
        '${bloc.runtimeType}: '
        '${change.currentState.runtimeType} → ${change.nextState.runtimeType}',
      );
    }
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    AppLogger.e('Bloc error: ${bloc.runtimeType}', error, stackTrace);
    super.onError(bloc, error, stackTrace);
  }
}
