import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config.dart';
import 'core/controller.dart';
import 'core/theme.dart';
import 'screens/auth.dart';
import 'screens/recover.dart';
import 'screens/shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!AppConfig.demo) {
    await Supabase.initialize(url:AppConfig.supabaseUrl,anonKey:AppConfig.supabaseAnonKey);
  }
  final controller = AppController();
  await controller.init();
  runApp(ThenicsApp(controller:controller));
}

class ThenicsApp extends StatelessWidget {
  final AppController controller;
  const ThenicsApp({super.key,required this.controller});
  @override Widget build(BuildContext context) => MaterialApp(
    title:'ThenicsAI',debugShowCheckedModeBanner:false,theme:thenicsTheme(),
    home:AnimatedBuilder(animation:controller,builder:(context,_)=>controller.passwordRecovery?RecoverScreen(controller:controller):controller.signedIn?MainShell(controller:controller):AuthScreen(controller:controller)),
  );
}
