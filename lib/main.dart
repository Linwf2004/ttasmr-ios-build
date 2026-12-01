import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'common/global.dart';
import 'config/config.dart';
import 'providers/setting.dart';
import 'providers/player.dart';
import 'providers/view_data.dart';
import 'pages/start_page.dart';
import 'services/api_service.dart';
import 'services/content_repo.dart';
import 'services/app_service.dart';
import 'services/common_service.dart';
import 'services/ad_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 启动顺序对齐安卓 MainApplication：
  //   1) 平台信息   2) 本地偏好   3) 广告 SDK   4) 远端 app_config
  await Global.init();
  await CommonService.init();
  await AdService.instance.init();
  await AppConfigLoader.load();

  runApp(const TtasmrApp());
}

class TtasmrApp extends StatelessWidget {
  const TtasmrApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingProvider()..load()),
        ChangeNotifierProvider(create: (_) => PlayerProvider()),
        ChangeNotifierProvider(create: (_) => ViewDataProvider()),
        ChangeNotifierProvider(create: (_) => ContentRepo()..loadInitial()),
        Provider<ApiService>(create: (_) => ApiService()),
        Provider<AppService>(create: (_) => AppService()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        builder: (context, child) {
          return MaterialApp(
            title: '天天静听',
            debugShowCheckedModeBanner: false,
            themeMode: ThemeMode.dark,
            darkTheme: AppTheme.dark,
            theme: AppTheme.light,
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('zh', 'CN'),
              Locale('en', 'US'),
            ],
            locale: const Locale('zh', 'CN'),
            home: const StartPage(),
          );
        },
      ),
    );
  }
}
