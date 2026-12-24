// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as image;
import 'package:testpress/christmas_season.dart';

/// Formats and prints colorized CLI messages.
class Logger {
  static const _reset = '\x1B[0m';
  static const _cyan = '\x1B[36m';
  static const _green = '\x1B[32m';
  static const _yellow = '\x1B[33m';
  static const _red = '\x1B[31m';

  static void info(String message) {
    print('$_cyan[INFO]$_reset $message');
  }

  static void success(String message) {
    print('$_green[SUCCESS]$_reset $message');
  }

  static void warn(String message) {
    print('$_yellow[WARN]$_reset $message');
  }

  static void error(String message) {
    print('$_red[ERROR]$_reset $message');
  }
}

/// Parses CLI arguments and environment variables.
CliArgs parseArgs(List<String> args, String scriptName) {
  String? configPath;
  String? apiBaseUrl;
  String platform = 'android';
  String mode = scriptName.contains('generate') ? 'release' : 'debug';
  final extraArgs = <String>[];

  for (final arg in args) {
    if (arg.startsWith('--config=')) {
      configPath = arg.substring('--config='.length);
    } else if (arg.startsWith('--api-base-url=')) {
      apiBaseUrl = arg.substring('--api-base-url='.length);
    } else if (arg.startsWith('--platform=')) {
      platform = arg.substring('--platform='.length).toLowerCase();
    } else if (arg.startsWith('--mode=')) {
      mode = arg.substring('--mode='.length).toLowerCase();
    } else if (arg == '--release' || arg == '--profile' || arg == '--debug') {
      mode = arg.substring(2).toLowerCase();
    } else {
      extraArgs.add(arg);
    }
  }

  if (platform != 'android' && platform != 'ios') {
    Logger.error(
      'Invalid --platform "$platform". Supported values are "android" or "ios".',
    );
    exit(1);
  }

  if (mode != 'debug' && mode != 'profile' && mode != 'release') {
    Logger.error(
      'Invalid --mode "$mode". Supported values are "debug", "profile", or "release".',
    );
    exit(1);
  }

  if (apiBaseUrl == null) {
    Logger.error('Missing required argument: --api-base-url');
    if (scriptName.contains('generate')) {
      print(
        'Usage: CLIENT_API_KEY=your_key dart run app/scripts/$scriptName --api-base-url=https://your-api.com [--config=config/your_client.json] [extra flutter args...]',
      );
    } else {
      print(
        'Usage: CLIENT_API_KEY=your_key dart run app/scripts/$scriptName --api-base-url=https://your-api.com [--platform=android|ios] [--mode=debug|profile|release] [--config=config/your_client.json] [extra flutter args...]',
      );
    }
    exit(1);
  }

  final apiKey = Platform.environment['CLIENT_API_KEY'];
  if (apiKey == null || apiKey.isEmpty) {
    Logger.error('Missing CLIENT_API_KEY environment variable.');
    print('Please provide it securely:');
    print('CLIENT_API_KEY="your_key" dart run app/scripts/$scriptName ...');
    exit(1);
  }

  return CliArgs(
    configPath: configPath,
    apiBaseUrl: apiBaseUrl,
    apiKey: apiKey,
    platform: platform,
    mode: mode,
    extraArgs: extraArgs,
  );
}

/// Runs the complete client setup, executes the given [action], and guarantees cleanup.
Future<void> runClientWorkflow(
  CliArgs cliArgs,
  Future<void> Function(ClientConfig config, String appDirPath) action,
) async {
  final downloadedFiles = <File>[];
  bool brandingUpdated = false;
  final appDir = Directory('app');
  final dependencyFiles = [
    File('${appDir.path}/pubspec.yaml'),
    File('${appDir.path}/pubspec.lock'),
  ];
  final originalDependencyFiles = await Future.wait(
    dependencyFiles.map(
      (file) async => await file.exists() ? file.readAsBytes() : null,
    ),
  );

  try {
    final client = await fetchClientConfig(cliArgs.apiBaseUrl, cliArgs.apiKey);
    Logger.info(
      'Applying configuration for: ${client.appName} (Platform: ${cliArgs.platform})',
    );

    downloadedFiles.addAll(
      await downloadClientAssets(
        client,
        appDir.path,
        platform: cliArgs.platform,
      ),
    );

    await updateNativeBranding(
      appName: client.appName,
      androidPackageName: client.packageName,
      iosBundleId: client.bundleId,
      platform: cliArgs.platform,
      workingDir: appDir.path,
    );

    if (cliArgs.platform == 'ios') {
      await updateIosGoogleConfig(appDir.path, client.iosClientId);
      await updateIosDeepLinkConfig(appDir.path, client);
    } else {
      await updateAndroidGoogleConfig(appDir.path, client.googleServicesJson);
      await updateAndroidDeepLinkConfig(appDir.path, client);
    }
    brandingUpdated = true;

    await updateZoomDependency(appDir.path, client.zoomEnabled);

    const christmasDefine = '--dart-define=CHRISTMAS_DECORATIONS=';
    final christmasOverride = cliArgs.extraArgs.lastWhere(
      (arg) => arg.startsWith(christmasDefine),
      orElse: () => '',
    );
    final christmas = christmasOverride.isNotEmpty
        ? christmasOverride.substring(christmasDefine.length)
        : readCustomDefines(cliArgs.configPath)['CHRISTMAS_DECORATIONS'];
    final iconConfig = await generateNativeIcons(
      appDir.path,
      platform: cliArgs.platform,
      christmas: isChristmasSeason(override: christmas),
    );
    if (iconConfig != null) {
      downloadedFiles.add(iconConfig);
    }

    await action(client, appDir.path);
  } catch (e) {
    Logger.error('$e');
  } finally {
    if (downloadedFiles.isNotEmpty) {
      await cleanupTempFiles(downloadedFiles);
    }
    if (brandingUpdated) {
      for (var index = 0; index < dependencyFiles.length; index++) {
        final file = dependencyFiles[index];
        final original = originalDependencyFiles[index];
        if (original != null) {
          await file.writeAsBytes(original);
        } else if (await file.exists()) {
          await file.delete();
        }
      }
      await restoreGitChanges(platform: cliArgs.platform);
    }
  }
}

/// Fetches remote configuration from `/api/v2.5/admin/cortex/app-config/`
/// and `/api/v2.3/settings/` concurrently.
Future<ClientConfig> fetchClientConfig(String apiBaseUrl, String apiKey) async {
  final normalizedBaseUrl = apiBaseUrl.endsWith('/')
      ? apiBaseUrl.substring(0, apiBaseUrl.length - 1)
      : apiBaseUrl;

  Logger.info('Fetching remote configuration from $normalizedBaseUrl...');

  final results = await Future.wait([
    http.get(
      Uri.parse('$normalizedBaseUrl/api/v2.5/admin/cortex/app-config/'),
      headers: {'API-access-key': apiKey},
    ),
    http.get(Uri.parse('$normalizedBaseUrl/api/v2.3/settings/')),
  ]);

  final appConfigRes = results[0];
  final settingsRes = results[1];

  if (appConfigRes.statusCode != 200) {
    throw Exception('Failed to fetch app-config: ${appConfigRes.statusCode}');
  }

  final remoteConfig = jsonDecode(appConfigRes.body) as Map<String, dynamic>;
  String? logoUrl;

  if (settingsRes.statusCode == 200) {
    final settingsData = jsonDecode(settingsRes.body);
    logoUrl = settingsData['photo'] as String?;
  }

  return ClientConfig.fromRemote(
    remoteConfig: remoteConfig,
    logoUrl: logoUrl,
    apiBaseUrl: apiBaseUrl,
  );
}

/// Downloads client assets (launcher icon, splash, login, institute logo, google plist).
Future<List<File>> downloadClientAssets(
  ClientConfig config,
  String appDirPath, {
  String platform = 'android',
}) async {
  final downloadedFiles = <File>[];

  if (config.launcherIconUrl != null) {
    final iconFile = await _downloadFile(
      config.launcherIconUrl!,
      '$appDirPath/assets/images/temp_launcher.png',
    );
    if (iconFile != null) downloadedFiles.add(iconFile);
  }

  if (config.splashScreenUrl != null) {
    Logger.info('Downloading splash screen...');
    final splashFile = await _downloadFile(
      config.splashScreenUrl!,
      '$appDirPath/assets/images/splash_screen_image.png',
    );
    if (splashFile != null) downloadedFiles.add(splashFile);
  }

  if (config.loginScreenUrl != null) {
    Logger.info('Downloading login screen image...');
    final loginFile = await _downloadFile(
      config.loginScreenUrl!,
      '$appDirPath/assets/images/login_screen_image.png',
    );
    if (loginFile != null) downloadedFiles.add(loginFile);
  }

  if (config.logoUrl != null && config.logoUrl!.isNotEmpty) {
    Logger.info('Downloading institute logo...');
    final logoFile = await _downloadFile(
      config.logoUrl!,
      '$appDirPath/assets/images/institute_logo.png',
    );
    if (logoFile != null) downloadedFiles.add(logoFile);
  }

  if (platform == 'ios' &&
      config.googlePlistUrl != null &&
      config.googlePlistUrl!.isNotEmpty) {
    Logger.info('Downloading GoogleService-Info.plist for iOS...');
    final plistFile = await _downloadFile(
      config.googlePlistUrl!,
      '$appDirPath/ios/Runner/GoogleService-Info.plist',
    );
    if (plistFile != null) downloadedFiles.add(plistFile);
  }

  return downloadedFiles;
}

Future<File?> _downloadFile(String url, String destPath) async {
  final response = await http.get(Uri.parse(url));
  if (response.statusCode != 200) {
    Logger.warn(
      'Failed to download asset from $url (HTTP ${response.statusCode}). Skipping...',
    );
    return null;
  }
  final file = File(destPath);
  if (!file.parent.existsSync()) {
    file.parent.createSync(recursive: true);
  }
  await file.writeAsBytes(response.bodyBytes);
  return file;
}

/// Updates native app name and platform identifier for the target platform.
Future<void> updateNativeBranding({
  required String appName,
  required String androidPackageName,
  required String iosBundleId,
  required String platform,
  required String workingDir,
}) async {
  if (platform == 'ios') {
    Logger.info(
      'Updating iOS app name ($appName) and bundle ID ($iosBundleId)...',
    );

    var result = await Process.run('dart', [
      'run',
      'rename',
      'setAppName',
      '--targets',
      'ios',
      '--value',
      appName,
    ], workingDirectory: workingDir);

    if (result.exitCode != 0) {
      throw Exception('Failed to update iOS app name: ${result.stderr}');
    }

    if (iosBundleId.isNotEmpty) {
      result = await Process.run('dart', [
        'run',
        'rename',
        'setBundleId',
        '--targets',
        'ios',
        '--value',
        iosBundleId,
      ], workingDirectory: workingDir);

      if (result.exitCode != 0) {
        throw Exception('Failed to update iOS bundle ID: ${result.stderr}');
      }
    }
  } else {
    Logger.info(
      'Updating Android app name ($appName) and package name ($androidPackageName)...',
    );

    var result = await Process.run('dart', [
      'run',
      'rename',
      'setAppName',
      '--targets',
      'android',
      '--value',
      appName,
    ], workingDirectory: workingDir);

    if (result.exitCode != 0) {
      throw Exception('Failed to update Android app name: ${result.stderr}');
    }

    if (androidPackageName.isNotEmpty) {
      result = await Process.run('dart', [
        'run',
        'rename',
        'setBundleId',
        '--targets',
        'android',
        '--value',
        androidPackageName,
      ], workingDirectory: workingDir);

      if (result.exitCode != 0) {
        throw Exception(
          'Failed to update Android package name: ${result.stderr}',
        );
      }
    }
  }
}

/// Updates iOS Google Sign-In config.
Future<void> updateIosGoogleConfig(
  String appDirPath,
  String iosClientId,
) async {
  Logger.info('Updating iOS Google Sign-In config...');
  String effectiveClientId = iosClientId.trim();
  if (effectiveClientId.toLowerCase() == 'null') {
    effectiveClientId = '';
  }
  String reversedClientId = '';

  final plistFile = File('$appDirPath/ios/Runner/GoogleService-Info.plist');
  if (plistFile.existsSync()) {
    try {
      final content = await plistFile.readAsString();
      final clientIdMatch = RegExp(
        r'<key>CLIENT_ID</key>\s*<string>([^<]+)</string>',
      ).firstMatch(content);
      final reversedClientIdMatch = RegExp(
        r'<key>REVERSED_CLIENT_ID</key>\s*<string>([^<]+)</string>',
      ).firstMatch(content);

      if (effectiveClientId.isEmpty) {
        final parsed = clientIdMatch?.group(1)?.trim();
        if (parsed != null && parsed.toLowerCase() != 'null') {
          effectiveClientId = parsed;
        }
      }
      if (reversedClientIdMatch != null) {
        final parsedReversed = reversedClientIdMatch.group(1)?.trim();
        if (parsedReversed != null && parsedReversed.toLowerCase() != 'null') {
          reversedClientId = parsedReversed;
        }
      }
    } catch (e) {
      Logger.warn('Failed to parse GoogleService-Info.plist: $e');
    }
  }

  // If no iOS Google Client ID is provided in remote config or plist, fallback to a placeholder
  // to prevent the native iOS SDK from throwing 'NSInvalidArgumentException' (SIGABRT crash).
  if (effectiveClientId.isEmpty) {
    Logger.warn(
      'No iOS Google Client ID found. Using placeholder to prevent native crash.',
    );
    effectiveClientId = 'unconfigured.apps.googleusercontent.com';
  }

  // Ensure reversedClientId is never empty if we have a valid effectiveClientId
  if (reversedClientId.isEmpty && effectiveClientId.isNotEmpty) {
    reversedClientId = effectiveClientId.split('.').reversed.join('.');
  }

  // Final sanity check to never write 'null' string
  if (effectiveClientId.toLowerCase() == 'null') {
    effectiveClientId = 'unconfigured.apps.googleusercontent.com';
  }
  if (reversedClientId.toLowerCase() == 'null') {
    reversedClientId = 'com.googleusercontent.apps.unconfigured';
  }

  final configFile = File('$appDirPath/ios/Flutter/GoogleConfig.xcconfig');
  if (!configFile.parent.existsSync()) {
    configFile.parent.createSync(recursive: true);
  }
  await configFile.writeAsString('''
GOOGLE_IOS_CLIENT_ID = $effectiveClientId
GOOGLE_REVERSED_CLIENT_ID = $reversedClientId
''');
}

/// Writes the per-institute Associated Domains entitlement for iOS Universal
/// Links using hosts resolved from the active client configuration.
Future<void> updateIosDeepLinkConfig(
  String appDirPath,
  ClientConfig client,
) async {
  final entitlementsFile = File('$appDirPath/ios/Runner/Runner.entitlements');
  if (!entitlementsFile.parent.existsSync()) return;

  final hosts = <String>{
    client.whiteLabeledHost.trim().toLowerCase(),
    client.deepLinkHost.trim().toLowerCase(),
  }.where((host) => host.isNotEmpty).toList();
  if (hosts.isEmpty) {
    Logger.info(
      'No iOS Associated Domains configured; resetting entitlements.',
    );
    await entitlementsFile.writeAsString(
      '''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict/>
</plist>
''',
    );
    return;
  }

  Logger.info('Configuring iOS Associated Domains: ${hosts.join(', ')}...');
  final entries = hosts
      .map((host) => '\t\t<string>applinks:${_escapeXml(host)}</string>')
      .join('\n');
  await entitlementsFile.writeAsString('''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
\t<key>com.apple.developer.associated-domains</key>
\t<array>
$entries
\t</array>
</dict>
</plist>
''');
}

String _escapeXml(String value) => value
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&apos;');

/// Updates Android Google Services configuration.
Future<void> updateAndroidDeepLinkConfig(
  String appDirPath,
  ClientConfig client,
) async {
  final gradleProps = File('$appDirPath/android/gradle.properties');
  if (!gradleProps.existsSync()) return;

  Logger.info(
    'Configuring Android App Links host: ${client.deepLinkHost} (${client.whiteLabeledHost})...',
  );

  var lines = await gradleProps.readAsLines();
  lines = lines.where((line) {
    final trimmed = line.trim();
    return !trimmed.startsWith('DEEP_LINK_HOST=') &&
        !trimmed.startsWith('WHITE_LABELED_HOST=') &&
        trimmed != '# Injected deep link host properties';
  }).toList();
  lines.add('');
  lines.add('# Injected deep link host properties');
  lines.add('DEEP_LINK_HOST=${client.deepLinkHost}');
  lines.add('WHITE_LABELED_HOST=${client.whiteLabeledHost}');
  await gradleProps.writeAsString('${lines.join('\n')}\n');
}

/// Downloads the client's Android release keystore (if configured) and injects
/// signing properties into `android/gradle.properties`.
///
/// Returns the absolute path to the downloaded keystore file, or `null` if
/// no keystore URL is configured or the download failed.
Future<String?> configureAndroidReleaseSigning(
  ClientConfig client,
  String appDirPath,
) async {
  final keystoreUrl = client.keystoreUrl;
  if (keystoreUrl == null || keystoreUrl.isEmpty) {
    return null;
  }

  Logger.info('Downloading Android keystore...');
  final keystoreFile = File('$appDirPath/android/app/keystore.jks');
  final downloaded = await _downloadFile(keystoreUrl, keystoreFile.path);
  if (downloaded == null) {
    return null;
  }

  final gradleProps = File('$appDirPath/android/gradle.properties');
  if (!gradleProps.existsSync()) {
    return keystoreFile.absolute.path;
  }

  var lines = await gradleProps.readAsLines();
  lines = lines.where((line) {
    final trimmed = line.trim();
    return !trimmed.startsWith('android.injected.signing.store.file=') &&
        !trimmed.startsWith('android.injected.signing.store.password=') &&
        !trimmed.startsWith('android.injected.signing.key.alias=') &&
        !trimmed.startsWith('android.injected.signing.key.password=') &&
        trimmed != '# Injected release signing properties';
  }).toList();
  lines.add('');
  lines.add('# Injected release signing properties');
  lines.add(
    'android.injected.signing.store.file=${keystoreFile.absolute.path}',
  );
  lines.add(
    'android.injected.signing.store.password=${client.keystorePassword ?? ""}',
  );
  lines.add('android.injected.signing.key.alias=${client.keyAlias ?? ""}');
  lines.add(
    'android.injected.signing.key.password=${client.keyPassword ?? ""}',
  );
  await gradleProps.writeAsString('${lines.join('\n')}\n');
  Logger.success(
    'Injected release signing properties into ${gradleProps.path}',
  );

  return keystoreFile.absolute.path;
}

/// Updates Android Google Services configuration.
Future<void> updateAndroidGoogleConfig(
  String appDirPath,
  dynamic googleServices,
) async {
  if (googleServices != null) {
    Logger.info('Writing android/app/google-services.json...');
    final file = File('$appDirPath/android/app/google-services.json');
    if (!file.parent.existsSync()) {
      file.parent.createSync(recursive: true);
    }
    await file.writeAsString(jsonEncode(googleServices));
  } else {
    Logger.warn('google_services_json not found in remote config. Skipping...');
  }
}

/// Adds or removes Zoom SDK native dependency in pubspec.yaml.
Future<void> updateZoomDependency(String appDirPath, bool enabled) async {
  final pubspecFile = File('$appDirPath/pubspec.yaml');
  if (!pubspecFile.existsSync()) return;

  var content = await pubspecFile.readAsString();
  if (content.contains('packages/zoom')) {
    content = content.replaceAll(
      RegExp(r'\s*#?\s*zoom:\s*\n\s*#?\s*path:\s*\.\./packages/zoom\s*\n'),
      '\n',
    );
    await pubspecFile.writeAsString(content);

    Logger.info(
      'Cleaned obsolete native Zoom dependency. Running flutter pub get...',
    );
    final pubGetResult = await Process.run('flutter', [
      'pub',
      'get',
    ], workingDirectory: appDirPath);

    if (pubGetResult.exitCode != 0) {
      Logger.warn('flutter pub get failed: ${pubGetResult.stderr}');
    }
  }
}

Map<String, String> readCustomDefines(String? configPath) {
  if (configPath == null || configPath.isEmpty) return {};
  final file = File(configPath);
  if (!file.existsSync()) return {};

  try {
    final content = jsonDecode(file.readAsStringSync());
    if (content is Map<String, dynamic>) {
      return content.map((key, value) => MapEntry(key, value.toString()));
    }
  } catch (error) {
    Logger.warn('Could not read custom config JSON: $error');
  }
  return {};
}

/// Generates native launcher icons from the downloaded client artwork.
Future<File?> generateNativeIcons(
  String workingDir, {
  String platform = 'android',
  bool christmas = false,
}) async {
  final iconFile = File('$workingDir/assets/images/temp_launcher.png');
  if (!iconFile.existsSync()) {
    Logger.warn('Launcher icon not found. Skipping native icon generation.');
    return null;
  }

  final isAndroid = platform == 'android';
  Logger.info(
    'Generating ${isAndroid ? "Android" : "iOS"} native launcher icons...',
  );
  final temporaryDir = christmas
      ? await Directory.systemTemp.createTemp('cortex-launcher-')
      : null;
  try {
    final iconConfig = File(
      '${temporaryDir?.path ?? workingDir}/flutter_launcher_icons.yaml',
    );
    var imagePath = 'assets/images/temp_launcher.png';
    if (temporaryDir != null) {
      final clientIcon = image.decodeImage(await iconFile.readAsBytes());
      final hat = image.decodePng(
        await File('$workingDir/scripts/assets/santa_hat.png').readAsBytes(),
      );
      if (clientIcon == null || hat == null) {
        throw const FormatException(
          'Could not decode Christmas launcher artwork',
        );
      }

      final hatWidth = (clientIcon.width * 0.48).round().clamp(
        1,
        clientIcon.width,
      );
      final overlay = image.copyResize(
        hat,
        width: hatWidth,
        interpolation: image.Interpolation.average,
      );
      final decorated = clientIcon.convert(numChannels: 4);
      image.compositeImage(
        decorated,
        overlay,
        dstX: (clientIcon.width * 0.42).round(),
        dstY: (clientIcon.height * 0.11).round(),
      );
      final output = File('${temporaryDir.path}/launcher.png');
      await output.writeAsBytes(image.encodePng(decorated));
      imagePath = output.path;
    }
    await iconConfig.writeAsString('''
flutter_launcher_icons:
  android: ${isAndroid ? "true" : "false"}
  ios: ${isAndroid ? "false" : "true"}
  remove_alpha_ios: ${christmas && !isAndroid}
  image_path: ${jsonEncode(imagePath)}
''');

    final result = await Process.run('dart', [
      'run',
      'flutter_launcher_icons',
      if (temporaryDir != null) ...['-f', iconConfig.path],
    ], workingDirectory: workingDir);

    if (result.exitCode != 0) {
      throw Exception('Failed to generate icons: ${result.stderr}');
    }
    return temporaryDir == null ? iconConfig : null;
  } finally {
    await temporaryDir?.delete(recursive: true);
  }
}

/// Cleans up temporary downloaded asset files.
Future<void> cleanupTempFiles(List<File> files) async {
  Logger.info('Cleaning up temporary files...');
  for (final file in files) {
    if (file.existsSync()) {
      await file.delete();
    }
  }
}

/// Restores git working tree to a clean state.
Future<void> restoreGitChanges({String platform = 'android'}) async {
  Logger.info('Cleaning up native configuration changes...');
  final pathsToCheckout = [if (platform == 'ios') 'app/ios' else 'app/android'];

  final checkoutResult = await Process.run('git', [
    'checkout',
    '--',
    ...pathsToCheckout,
  ]);
  if (checkoutResult.exitCode != 0) {
    Logger.warn('git checkout failed: ${checkoutResult.stderr}');
  }

  final cleanResult = await Process.run('git', [
    'clean',
    '-fd',
    if (platform == 'ios') 'app/ios' else 'app/android',
  ]);
  if (cleanResult.exitCode != 0) {
    Logger.warn('git clean failed: ${cleanResult.stderr}');
  }

  if (checkoutResult.exitCode == 0 && cleanResult.exitCode == 0) {
    Logger.success('Workspace restored cleanly.');
  }
}

/// Strongly typed container for remote client configuration.
class ClientConfig {
  final String appName;
  final String bundleId;
  final String packageName;
  final String apiBaseUrl;
  final String? logoUrl;
  final String? launcherIconUrl;
  final String? splashScreenUrl;
  final String? loginScreenUrl;
  final String? launchImageUrl;
  final String? serverClientId;
  final String? primaryColor;
  final String? secondaryColor;
  final String? tertiaryColor;
  final String appVersion;
  final String androidBuildNumber;
  final String iosBuildNumber;
  final bool zoomEnabled;
  final String iosClientId;
  final String? googlePlistUrl;
  final dynamic googleServicesJson;
  final String? keystoreUrl;
  final String? keyAlias;
  final String? keystorePassword;
  final String? keyPassword;
  final String? playConsoleKeyUrl;
  final String? appleApiKeyUrl;
  final String? appleKeyId;
  final String? appleIssuerId;
  final String? appleTeamId;
  final String? appStoreAppId;
  final String? whiteLabeledHostUrl;

  const ClientConfig({
    required this.appName,
    required this.bundleId,
    required this.packageName,
    required this.apiBaseUrl,
    required this.logoUrl,
    required this.launcherIconUrl,
    required this.splashScreenUrl,
    required this.loginScreenUrl,
    this.launchImageUrl,
    required this.serverClientId,
    required this.primaryColor,
    this.secondaryColor,
    this.tertiaryColor,
    required this.appVersion,
    required this.androidBuildNumber,
    required this.iosBuildNumber,
    required this.zoomEnabled,
    required this.iosClientId,
    this.googlePlistUrl,
    required this.googleServicesJson,
    this.keystoreUrl,
    this.keyAlias,
    this.keystorePassword,
    this.keyPassword,
    this.playConsoleKeyUrl,
    this.appleApiKeyUrl,
    this.appleKeyId,
    this.appleIssuerId,
    this.appleTeamId,
    this.appStoreAppId,
    this.whiteLabeledHostUrl,
  });

  factory ClientConfig.fromRemote({
    required Map<String, dynamic> remoteConfig,
    required String? logoUrl,
    required String apiBaseUrl,
  }) {
    final androidCode = remoteConfig['android_version_code'].toString();
    final iosCode = remoteConfig['ios_version_code'].toString();
    final pkgName = remoteConfig['package_name'].toString();
    final bundleId = remoteConfig['bundle_id'].toString();

    return ClientConfig(
      appName: remoteConfig['app_name'].toString(),
      bundleId: bundleId,
      packageName: pkgName,
      apiBaseUrl: apiBaseUrl,
      logoUrl: logoUrl,
      launcherIconUrl:
          remoteConfig['app_icon']?.toString() ??
          remoteConfig['launcher_xxxhdpi']?.toString(),
      splashScreenUrl: remoteConfig['splash_screen']?.toString(),
      loginScreenUrl:
          remoteConfig['login_image']?.toString() ??
          remoteConfig['login_screen_image']?.toString(),
      launchImageUrl: remoteConfig['launch_image']?.toString(),
      serverClientId: remoteConfig['server_client_id']?.toString(),
      primaryColor: remoteConfig['primary_color']?.toString(),
      secondaryColor: remoteConfig['secondary_color']?.toString(),
      tertiaryColor: remoteConfig['tertiary_color']?.toString(),
      appVersion: remoteConfig['version']?.toString() ?? '0.1.0',
      androidBuildNumber: androidCode,
      iosBuildNumber: iosCode,
      zoomEnabled: remoteConfig['zoom_enabled'] as bool? ?? false,
      iosClientId: remoteConfig['ios_client_id']?.toString() ?? '',
      googlePlistUrl: remoteConfig['google_plist']?.toString(),
      googleServicesJson: remoteConfig['google_services_json'],
      keystoreUrl: remoteConfig['keystore_file']?.toString(),
      keyAlias: remoteConfig['key_alias']?.toString(),
      keystorePassword: remoteConfig['keystore_password']?.toString(),
      keyPassword: remoteConfig['key_password']?.toString(),
      playConsoleKeyUrl: remoteConfig['play_console_key_file']?.toString(),
      appleApiKeyUrl: remoteConfig['apple_api_key']?.toString(),
      appleKeyId: remoteConfig['apple_key_id']?.toString(),
      appleIssuerId: remoteConfig['apple_issuer_id']?.toString(),
      appleTeamId: remoteConfig['team_id']?.toString(),
      appStoreAppId: remoteConfig['app_store_app_id']?.toString(),
      whiteLabeledHostUrl: remoteConfig['white_labeled_host_url']?.toString(),
    );
  }

  /// The primary host for deep links (e.g. `staging.testpress.in` or `siddhiprep.testpress.in`).
  String get deepLinkHost {
    final uri = Uri.tryParse(apiBaseUrl);
    return uri?.host.isNotEmpty == true ? uri!.host : 'testpress.in';
  }

  /// The white-labeled host for deep links (e.g. `learn.siddhiprep.com`),
  /// falling back to [deepLinkHost] if not configured.
  String get whiteLabeledHost {
    if (whiteLabeledHostUrl != null && whiteLabeledHostUrl!.isNotEmpty) {
      final normalized = whiteLabeledHostUrl!.startsWith('http')
          ? whiteLabeledHostUrl!
          : 'https://$whiteLabeledHostUrl';
      final uri = Uri.tryParse(normalized);
      if (uri != null && uri.host.isNotEmpty) {
        return uri.host;
      }
    }
    return deepLinkHost;
  }

  /// Builds the common `--dart-define` list for Flutter commands.
  List<String> toDartDefines({String? configPath, String appDirPath = 'app'}) {
    final defines = <String>[
      '--dart-define=API_BASE_URL=$apiBaseUrl',
      '--dart-define=DEEP_LINK_HOST=$deepLinkHost',
      '--dart-define=WHITE_LABELED_HOST=$whiteLabeledHost',
    ];

    if (configPath != null && configPath.isNotEmpty) {
      defines.add('--dart-define-from-file=../$configPath');
    }

    final logoFile = File('$appDirPath/assets/images/institute_logo.png');
    if (logoFile.existsSync()) {
      defines.add(
        '--dart-define=INSTITUTE_LOGO_PATH=assets/images/institute_logo.png',
      );
    }

    if (appName.isNotEmpty) {
      defines.add('--dart-define=INSTITUTE_NAME=$appName');
    }

    if (serverClientId != null && serverClientId!.isNotEmpty) {
      defines.add('--dart-define=GOOGLE_SERVER_CLIENT_ID=$serverClientId');
    }

    if (primaryColor != null && primaryColor!.isNotEmpty) {
      defines.add('--dart-define=PRIMARY_COLOR=$primaryColor');
    }

    final bpApiKey = readBrilliantPalaApiKey();
    if (bpApiKey.isNotEmpty) {
      defines.add('--dart-define=BRILLIANT_PALA_ERP_API_KEY=$bpApiKey');
    } else if (_isBrilliantPalaTarget(
      configPath: configPath,
      apiBaseUrl: apiBaseUrl,
    )) {
      Logger.warn(
        'BRILLIANT_PALA_ERP_API_KEY is not set for Brilliant Pala build; '
        'announcements will remain disabled.',
      );
    }

    return defines;
  }
}

bool _isBrilliantPalaTarget({String? configPath, required String apiBaseUrl}) {
  if ((configPath ?? '').toLowerCase().contains('brilliantpala')) {
    return true;
  }
  final host = Uri.tryParse(apiBaseUrl)?.host.toLowerCase() ?? '';
  return host == 'brilliantpalalms.testpress.in' ||
      host == 'elearn.brilliantpala.org';
}

/// Reads `BRILLIANT_PALA_ERP_API_KEY` (or lowercase alias) from the environment.
String readBrilliantPalaApiKey() {
  return (Platform.environment['BRILLIANT_PALA_ERP_API_KEY'] ??
          Platform.environment['brilliant_pala_erp_api_key'] ??
          '')
      .trim();
}

/// CLI arguments passed to the script.
class CliArgs {
  final String? configPath;
  final String apiBaseUrl;
  final String apiKey;
  final String platform;
  final String mode;
  final List<String> extraArgs;

  const CliArgs({
    required this.configPath,
    required this.apiBaseUrl,
    required this.apiKey,
    this.platform = 'android',
    this.mode = 'debug',
    this.extraArgs = const [],
  });
}
