import 'package:flutter/material.dart';

class Ink {
  static const background = Color(0xFF090D13);
  static const surface = Color(0xFF151B24);
  static const surfaceLight = Color(0xFF222B36);
  static const lime = Color(0xFFBCF36E);
  static const coral = Color(0xFFFF907D);
  static const lavender = Color(0xFFA79DF4);
  static const muted = Color(0xFFA3AEBD);
  static const white = Color(0xFFF6F8FA);
}

ThemeData thenicsTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: Ink.background,
    colorScheme: const ColorScheme.dark(primary: Ink.lime, onPrimary: Ink.background, surface: Ink.surface, onSurface: Ink.white, secondary: Ink.lavender),
    textTheme: base.textTheme.apply(bodyColor: Ink.white, displayColor: Ink.white).copyWith(
      headlineLarge: const TextStyle(fontSize:38, fontWeight:FontWeight.w800, letterSpacing:-1.7, color: Ink.white, height:1.1),
      headlineMedium: const TextStyle(fontSize:28, fontWeight:FontWeight.w800, letterSpacing:-1, color:Ink.white),
      titleLarge: const TextStyle(fontSize:21, fontWeight:FontWeight.w700, color: Ink.white),
      bodyMedium: const TextStyle(fontSize:14, color: Ink.muted, height:1.5),
    ),
    appBarTheme: const AppBarTheme(backgroundColor:Ink.background, elevation:0, centerTitle:false, foregroundColor:Ink.white),
    inputDecorationTheme: InputDecorationTheme(filled:true,fillColor:Ink.surface, hintStyle: const TextStyle(color:Ink.muted), contentPadding:const EdgeInsets.symmetric(horizontal:18,vertical:17), border:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:BorderSide.none), focusedBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:Ink.lime))),
    elevatedButtonTheme: ElevatedButtonThemeData(style:ElevatedButton.styleFrom(backgroundColor:Ink.lime,foregroundColor:Ink.background,minimumSize:const Size(0,54),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),textStyle:const TextStyle(fontWeight:FontWeight.w800,fontSize:15))),
    outlinedButtonTheme: OutlinedButtonThemeData(style:OutlinedButton.styleFrom(foregroundColor:Ink.white,minimumSize:const Size(0,52),side:const BorderSide(color:Ink.surfaceLight),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(15)))),
    dividerTheme: const DividerThemeData(color:Ink.surfaceLight),
  );
}
