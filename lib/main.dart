import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shababi_admin/core/locale/locale_cubit.dart';
import 'package:shababi_admin/core/utils/app_localizations.dart';
import 'package:shababi_admin/core/utils/cache_helper.dart';
import 'package:shababi_admin/core/utils/colors.dart';
import 'package:shababi_admin/core/utils/constats.dart';
import 'package:shababi_admin/core/utils/functions.dart';
import 'package:shababi_admin/core/utils/routs.dart';
import 'package:shababi_admin/core/utils/services_locater.dart';
import 'package:shababi_admin/core/utils/styles.dart';
import 'package:shababi_admin/features/basketball/presentation/views/basketball_display.dart';
import 'package:shababi_admin/features/home/presentation/views/home_screen.dart';
import 'package:shababi_admin/features/volleyball/presentation/views-models/cubit/volleyball_teams_cubit.dart';

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp(
  //   options: DefaultFirebaseOptions.currentPlatform,
  // );
  await CacheHelper.init();
  setupLocatorServices();
  enableScreenshot();
  // await FirebaseApi().initNotifications();
  if (args.firstOrNull == 'multi_window_mode') {
    runApp(const DisplayApp());
  } else {
    runApp(const MyApp());
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => LocaleCubit()..getSaveLanguage()),
        BlocProvider<VolleyballTeamsCubit>(
          create: (context) => VolleyballTeamsCubit(),
        ),
      ],
      child: BlocBuilder<LocaleCubit, ChangeLocaleState>(
        builder: (context, state) {
          return MaterialApp(
            navigatorKey: navigatorKey,
            locale: Locale("en"),
            //locale: state.locale,
            supportedLocales: const [Locale("en"), Locale("ar")],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            localeResolutionCallback: (deviceLocal, supportedLocales) {
              for (var locale in supportedLocales) {
                if (deviceLocal != null &&
                    deviceLocal.languageCode == locale.languageCode) {
                  return deviceLocal;
                }
              }
              return supportedLocales.first;
            },
            title: 'Shababi Admin',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              appBarTheme: AppBarTheme(
                backgroundColor: AppColors.backgroundColor,
                scrolledUnderElevation: 0,
                centerTitle: true,
                elevation: 0,
                titleTextStyle: Styles.textStyle18.copyWith(
                  color: AppColors.backgroundColor,
                ),
              ),
              fontFamily: "digital-7",
              scaffoldBackgroundColor: AppColors.backgroundColor,
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primaryColors,
              ),
              useMaterial3: true,
            ),
            initialRoute: HomeScreen.routeName,
            routes: Routes.routes,
          );
        },
      ),
    );
  }
}

class DisplayApp extends StatelessWidget {
  const DisplayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Basketball Display',
      theme: ThemeData.dark(),
      home: const BasketballDisplay(
        // Initial data can be passed here if needed,
        // but we'll use a listener to update it.
        teamAScore: 0,
        teamBScore: 0,
        teamAName: 'TEAM A',
        teamBName: 'TEAM B',
        currentQuarter: 1,
        teamAFouls: 0,
        teamBFouls: 0,
        mainTime: Duration(minutes: 12),
        shotClockTime: Duration(seconds: 24),
        breakMessage: '',
      ),
    );
  }
}
