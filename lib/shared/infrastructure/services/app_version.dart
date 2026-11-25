import 'package:nexo/shared/utils/log.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_version.g.dart';

const String _tag = 'AppVersion';

/// Versión instalada («0.1.0 (1)»), o nula si el sistema no la da (en los
/// tests no hay plataforma). Se muestra al pie del menú lateral.
@Riverpod(keepAlive: true)
Future<String?> appVersion(Ref ref) async {
  try {
    final PackageInfo info = await PackageInfo.fromPlatform();
    return '${info.version} (${info.buildNumber})';
  } on Object catch (error) {
    Log.w(tag: _tag, message: 'Sin versión: $error');
    return null;
  }
}
