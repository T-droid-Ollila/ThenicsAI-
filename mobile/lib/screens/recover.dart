import 'package:flutter/material.dart';
import '../core/controller.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

/// Shown after Supabase emits passwordRecovery from an authenticated deep link.
class RecoverScreen extends StatefulWidget {
  final AppController controller;
  const RecoverScreen({super.key, required this.controller});
  @override State<RecoverScreen> createState() => _RecoverScreenState();
}
class _RecoverScreenState extends State<RecoverScreen> {
  final pass = TextEditingController();
  final confirm = TextEditingController();
  bool waiting = false;
  @override void dispose(){pass.dispose();confirm.dispose();super.dispose();}
  Future<void> save() async {
    if(pass.text.length < 8 || pass.text != confirm.text){showMessage(context,'Use at least 8 characters and matching passwords.');return;}
    setState(()=>waiting=true);
    try {await widget.controller.finishPasswordRecovery(pass.text);}
    catch(e){if(mounted)showMessage(context,'Password update failed: $e');}
    if(mounted)setState(()=>waiting=false);
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const BrandMark(compact:true)),body:ListView(padding:const EdgeInsets.all(24),children:[
    heading('Account security','Choose a new password',subtitle:'You opened a verified recovery link. Set a new password to secure your account.'),const SizedBox(height:24),
    TextField(controller:pass,obscureText:true,decoration:const InputDecoration(labelText:'New password')),const SizedBox(height:12),TextField(controller:confirm,obscureText:true,decoration:const InputDecoration(labelText:'Repeat password')),const SizedBox(height:22),ElevatedButton(onPressed:waiting?null:save,child:Text(waiting?'Updating...':'Update password')),
  ]));
}
