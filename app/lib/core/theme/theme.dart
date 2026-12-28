import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'palette.dart';

const _body = 'Archivo';
const _display = 'ArchivoLarge';

/// Text styles by role. Large figures and titles use the wide cut of Archivo,
/// everything else the regular one.
class Type {
  static const figure = TextStyle(
      fontFamily: _display,
      fontWeight: FontWeight.w700,
      fontSize: 52,
      height: 1,
      letterSpacing: -1.5,
      fontFeatures: [FontFeature.tabularFigures()]);
  static const title = TextStyle(
      fontFamily: _display,
      fontWeight: FontWeight.w700,
      fontSize: 25,
      height: 1.15,
      letterSpacing: -.4);
  static const section = TextStyle(
      fontFamily: _display,
      fontWeight: FontWeight.w600,
      fontSize: 17,
      height: 1.25,
      letterSpacing: -.1);
  static const strong =
      TextStyle(fontWeight: FontWeight.w600, fontSize: 16, height: 1.3);
  static const body = TextStyle(fontSize: 16, height: 1.45);
  static const small = TextStyle(fontSize: 14, height: 1.35);
  static const label = TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 13.5,
      height: 1.2,
      fontFeatures: [FontFeature.tabularFigures()]);
}

ThemeData buildTheme(Palette p) {
  final scheme = ColorScheme.fromSeed(
    seedColor: p.accent,
    brightness: p.dark ? Brightness.dark : Brightness.light,
  ).copyWith(
    primary: p.accentInk,
    onPrimary: readableOn(p.canvas, p.accentInk),
    primaryContainer: p.accentWash,
    onPrimaryContainer: p.accentInk,
    surface: p.surface,
    onSurface: p.ink,
    onSurfaceVariant: p.inkSoft,
    outline: p.inkSoft,
    outlineVariant: p.line,
    error: p.red.ink,
    surfaceTint: Colors.transparent,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: _body,
    scaffoldBackgroundColor: p.canvas,
    canvasColor: p.canvas,
    splashFactory: InkSparkle.splashFactory,
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
  final field = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: p.line, width: 1.4));
  const buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)));
  return base.copyWith(
    listTileTheme: ListTileThemeData(
      iconColor: p.ink,
      titleTextStyle: Type.strong.copyWith(fontFamily: _body, color: p.ink),
      subtitleTextStyle:
          Type.small.copyWith(fontFamily: _body, color: p.inkSoft),
    ),
    extensions: [p],
    textTheme: base.textTheme
        .copyWith(
          bodyLarge: Type.body,
          bodyMedium: Type.body,
          bodySmall: Type.small,
          titleLarge: Type.title,
          titleMedium: Type.section,
          labelLarge: Type.strong,
        )
        .apply(fontFamily: _body, bodyColor: p.ink, displayColor: p.ink),
    dividerTheme: DividerThemeData(color: p.line, space: 1, thickness: 1),
    iconTheme: IconThemeData(color: p.ink, size: 24),
    appBarTheme: AppBarTheme(
      backgroundColor: p.canvas,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: Type.section.copyWith(color: p.ink),
      systemOverlayStyle:
          p.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        textStyle: Type.strong.copyWith(fontFamily: _body),
        shape: buttonShape,
        backgroundColor: p.accent,
        foregroundColor: p.onAccent,
        disabledBackgroundColor: p.line,
        disabledForegroundColor: p.inkSoft,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        textStyle: Type.strong.copyWith(fontFamily: _body),
        shape: buttonShape,
        foregroundColor: p.ink,
        side: BorderSide(color: p.line, width: 1.4),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        textStyle: Type.strong.copyWith(fontFamily: _body),
        foregroundColor: p.accentInk,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      border: field,
      enabledBorder: field,
      focusedBorder:
          field.copyWith(borderSide: BorderSide(color: p.accentInk, width: 2)),
      errorBorder:
          field.copyWith(borderSide: BorderSide(color: p.red.ink, width: 1.6)),
      focusedErrorBorder:
          field.copyWith(borderSide: BorderSide(color: p.red.ink, width: 2)),
      errorStyle: Type.small.copyWith(color: p.red.ink),
      errorMaxLines: 3,
      hintStyle: Type.body.copyWith(color: p.inkSoft),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: p.line,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
    ),
    dialogTheme: DialogTheme(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: Type.section.copyWith(color: p.ink, fontSize: 19),
      contentTextStyle: Type.body.copyWith(color: p.ink, fontFamily: _body),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.dark ? p.raised : p.ink,
      contentTextStyle:
          Type.small.copyWith(color: Colors.white, fontFamily: _body),
      actionTextColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accentInk),
    sliderTheme: SliderThemeData(
      activeTrackColor: p.accentInk,
      thumbColor: p.accentInk,
      inactiveTrackColor: p.line,
      trackHeight: 6,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: _RiseTransition(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
}

/// Pages slide in a short way from the right while fading, and the page
/// underneath steps back a little.
class _RiseTransition extends PageTransitionsBuilder {
  const _RiseTransition();

  @override
  Widget buildTransitions<T>(
      PageRoute<T> route,
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final enter = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic);
    final leave =
        CurvedAnimation(parent: secondaryAnimation, curve: Curves.easeInOut);
    return FadeTransition(
      opacity: enter,
      child: SlideTransition(
        position:
            Tween(begin: const Offset(.09, 0), end: Offset.zero).animate(enter),
        child: SlideTransition(
          position: Tween(begin: Offset.zero, end: const Offset(-.05, 0))
              .animate(leave),
          child: child,
        ),
      ),
    );
  }
}
