import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:unipal_brand/unipal_brand.dart';

import 'config.dart';
import 'i18n.dart';
import 'screens/lead_screen.dart';
import 'screens/leads_screen.dart';
import 'screens/login_screen.dart';
import 'screens/more_screen.dart';
import 'screens/new_lead_screen.dart';
import 'screens/shell.dart';
import 'screens/today_screen.dart';
import 'session.dart';

class UnipalApp extends StatefulWidget {
  const UnipalApp({super.key, required this.session});

  final SessionController session;

  @override
  State<UnipalApp> createState() => _UnipalAppState();
}

class _UnipalAppState extends State<UnipalApp> {
  late final GoRouter _router = GoRouter(
    refreshListenable: widget.session,
    redirect: (context, state) {
      final atLogin = state.matchedLocation == '/login';
      if (!widget.session.signedIn) return atLogin ? null : '/login';
      return atLogin ? '/' : null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      ShellRoute(
        builder: (_, state, child) => Shell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (_, _) => const NoTransitionPage(child: TodayScreen()),
          ),
          GoRoute(
            path: '/leads',
            pageBuilder: (_, state) => NoTransitionPage(
              key: state.pageKey,
              child: LeadsScreen(
                mine: state.uri.queryParameters['mine'] == '1',
                due: state.uri.queryParameters['due'] == '1',
              ),
            ),
          ),
          GoRoute(
            path: '/more',
            pageBuilder: (_, _) => const NoTransitionPage(child: MoreScreen()),
          ),
        ],
      ),
      // Full-screen pages on top of the tabs.
      GoRoute(path: '/lead/new', builder: (_, _) => const NewLeadScreen()),
      GoRoute(
        path: '/lead/:id',
        builder: (_, state) => LeadScreen(id: state.pathParameters['id']!),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return SessionScope(
      session: widget.session,
      child: ListenableBuilder(
        listenable: widget.session,
        builder: (context, _) {
          // The company decides the accent, exactly like data-brand on the web (its slug is known before sign-in).
          final brand =
              UnipalBrand.values.asNameMap()[widget.session.company?.slug ?? companySlug] ?? UnipalBrand.group;
          return MaterialApp.router(
            onGenerateTitle: (context) => context.s.appName,
            debugShowCheckedModeBanner: false,
            theme: _withBrandFont(UnipalTheme.light(brand)),
            darkTheme: _withBrandFont(UnipalTheme.dark(brand)),
            // One look everywhere: the screens are designed on the light palette.
            themeMode: ThemeMode.light,
            locale: widget.session.locale,
            supportedLocales: [for (final l in S.supported) Locale(l)],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}

/// UnipalTheme gives button labels and the app bar title text styles without a font family, so they
/// fall back to the system font. Put the brand typeface on them like the rest of the text.
ThemeData _withBrandFont(ThemeData theme) {
  TextStyle? font(TextStyle? style) =>
      style?.copyWith(fontFamily: UnipalFonts.latin, fontFamilyFallback: UnipalFonts.fallback);
  ButtonStyle? button(ButtonStyle? style) => style?.copyWith(
    textStyle: style.textStyle == null
        ? null
        : WidgetStateProperty.resolveWith((states) => font(style.textStyle!.resolve(states))),
  );
  return theme.copyWith(
    appBarTheme: theme.appBarTheme.copyWith(titleTextStyle: font(theme.appBarTheme.titleTextStyle)),
    filledButtonTheme: FilledButtonThemeData(style: button(theme.filledButtonTheme.style)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: button(theme.outlinedButtonTheme.style)),
    elevatedButtonTheme: ElevatedButtonThemeData(style: button(theme.elevatedButtonTheme.style)),
  );
}
