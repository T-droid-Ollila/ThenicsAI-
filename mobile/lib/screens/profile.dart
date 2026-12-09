import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/controller.dart';
import '../core/theme.dart';
import '../models/data.dart';
import '../widgets/common.dart';
import 'pricing.dart';
import 'progress.dart';

class ProfileScreen extends StatelessWidget {
  final AppController controller;
  const ProfileScreen({super.key,required this.controller});
  Future<void> edit(BuildContext context) async {
    final name=TextEditingController(text:controller.profile.name);
    var goal=controller.profile.goal;
    var level=controller.profile.level;
    final updated=await showDialog<ProfileData>(context:context,builder:(dialogContext)=>StatefulBuilder(builder:(context,refresh)=>AlertDialog(backgroundColor:Ink.surface,title:const Text('Edit your profile'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:name,decoration:const InputDecoration(labelText:'Display name')),const SizedBox(height:12),DropdownButtonFormField<String>(initialValue:goal,decoration:const InputDecoration(labelText:'Fitness goal'),items:['Build strength','General fitness','Improve endurance'].map((s)=>DropdownMenuItem(value:s,child:Text(s))).toList(),onChanged:(v)=>refresh(()=>goal=v??goal)),const SizedBox(height:12),DropdownButtonFormField<String>(initialValue:level,decoration:const InputDecoration(labelText:'Experience'),items:['Beginner','Intermediate','Advanced'].map((s)=>DropdownMenuItem(value:s,child:Text(s))).toList(),onChanged:(v)=>refresh(()=>level=v??level))])),actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext),child:const Text('Cancel')),ElevatedButton(onPressed:()=>Navigator.pop(dialogContext,ProfileData(name:name.text.trim().isEmpty?'Athlete':name.text.trim(),goal:goal,level:level,equipment:controller.profile.equipment)),child:const Text('Save'))])));
    name.dispose();
    if(updated!=null){try{await controller.saveProfile(updated);if(context.mounted)showMessage(context,'Profile updated.');}catch(e){if(context.mounted)showMessage(context,'Update failed: $e');}}
  }
  Future<void> legal(BuildContext context,String key,String label) async {
    final url=const String.fromEnvironment('PRIVACY_URL');
    final terms=const String.fromEnvironment('TERMS_URL');
    final target=key=='privacy'?url:terms;
    if(target.isEmpty){showMessage(context,'$label URL must be published and configured before launch.');return;}
    try{await launchUrl(Uri.parse(target),mode:LaunchMode.externalApplication);}catch(e){if(context.mounted)showMessage(context,'Could not open $label');}
  }
  Future<void> removeAccount(BuildContext context) async {
    final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Delete account?'),content:const Text('This deletes your ThenicsAI profile, manual logs and saved plans. Your Google Play subscription must be cancelled separately. This cannot be undone.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Keep account')),TextButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Delete',style:TextStyle(color:Ink.coral)))]));
    if(yes!=true)return;
    try{await controller.deleteAccount();}catch(e){if(context.mounted)showMessage(context,'Account deletion failed: $e');}
  }
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.fromLTRB(21,16,21,25),children:[
    heading('Your space','Athlete profile',subtitle:'Manage your details, progress, and subscription.'),const SizedBox(height:22),
    Panel(child:Row(children:[const CircleAvatar(radius:30,backgroundColor:Ink.surfaceLight,child:Icon(Icons.person_outline,size:30,color:Ink.lime)),const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(controller.profile.name,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w800)),const SizedBox(height:4),Text(controller.email,style:const TextStyle(fontSize:11,color:Ink.muted)),const SizedBox(height:7),Pill(controller.pro?'PRO MEMBER':'STARTER',color:controller.pro?Ink.lime:Ink.lavender)])),IconButton(onPressed:()=>edit(context),icon:const Icon(Icons.edit_outlined,color:Ink.white))])),const SizedBox(height:24),
    const SectionHeader(title:'Account'),_SettingTile(icon:Icons.person_outline,title:'Edit personal goals',subtitle:'Experience, goals, identity',onTap:()=>edit(context)),_SettingTile(icon:Icons.insights_outlined,title:'Progress & history',subtitle:'Review manually tracked sessions',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ProgressScreen(controller:controller)))),
    const SizedBox(height:22),const SectionHeader(title:'Membership'),_SettingTile(icon:Icons.workspace_premium_outlined,title:'Plans & pricing',subtitle:'Explore membership tiers',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>PricingScreen(controller:controller)))),_SettingTile(icon:Icons.receipt_long_outlined,title:'Billing & subscriptions',subtitle:'Check, restore and manage purchases',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>BillingScreen(controller:controller)))),
    const SizedBox(height:22),const SectionHeader(title:'Trust & support'),_SettingTile(icon:Icons.shield_outlined,title:'Privacy policy',subtitle:'Data processing & retention',onTap:()=>legal(context,'privacy','Privacy policy')),_SettingTile(icon:Icons.description_outlined,title:'Terms of service',subtitle:'Your rights and responsibilities',onTap:()=>legal(context,'terms','Terms of service')),_SettingTile(icon:Icons.delete_forever_outlined,title:'Delete account',subtitle:'Remove your account and app records',onTap:()=>removeAccount(context)),
    const SizedBox(height:23),SizedBox(width:double.infinity,child:OutlinedButton.icon(onPressed:controller.signOut,icon:const Icon(Icons.logout),label:const Text('Sign out'))),const SizedBox(height:15),const Center(child:Text('ThenicsAI · Preview build 0.1.0',style:TextStyle(fontSize:11,color:Ink.muted))),
  ]);
}
class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title,subtitle;
  final VoidCallback onTap;
  const _SettingTile({required this.icon,required this.title,required this.subtitle,required this.onTap});
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.only(bottom:9),child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(17),child:Panel(padding:const EdgeInsets.symmetric(horizontal:15,vertical:15),child:Row(children:[Icon(icon,color:Ink.lime),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.w700)),const SizedBox(height:3),Text(subtitle,style:const TextStyle(fontSize:11,color:Ink.muted))])),const Icon(Icons.chevron_right,color:Ink.muted)]))));
}
