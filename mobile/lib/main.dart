import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'app/router.dart';
import 'app/session_controller.dart';
import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'di/app_dependencies.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent));
  runApp(CareNearApp(deps: AppDependencies.create()));
}

class CareNearApp extends StatefulWidget {
  const CareNearApp({super.key, required this.deps});
  final AppDependencies deps;

  @override
  State<CareNearApp> createState() => _CareNearAppState();
}

class _CareNearAppState extends State<CareNearApp> {
  late final SessionController _session = SessionController(widget.deps.auth, widget.deps.location);
  late final GoRouter _router = buildRouter(_session);

  @override
  void initState() {
    super.initState();
    if (AppConfig.useMockData && AppConfig.demoRoute.isNotEmpty) {
      void open() {
        if (!_session.isSignedIn) return;
        _session.removeListener(open);
        WidgetsBinding.instance.addPostFrameCallback((_) => _router.push(AppConfig.demoRoute));
      }
      _session.addListener(open);
    }
  }

  @override
  void dispose() {
    _router.dispose();
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
        providers: [
          Provider<AppDependencies>.value(value: widget.deps),
          ChangeNotifierProvider<SessionController>.value(value: _session),
        ],
        child: MaterialApp.router(
          title: AppConfig.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          routerConfig: _router,
        ),
      );
}
