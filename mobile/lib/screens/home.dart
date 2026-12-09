import 'package:flutter/material.dart';
import '../core/controller.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'progress.dart';

class HomeScreen extends StatelessWidget {
  final AppController controller;
  const HomeScreen({super.key,required this.controller});
  @override Widget build(BuildContext context) {
    final completed=controller.sessions.length;
    final minutes=(controller.sessions.fold<int>(0,(sum,s)=>sum+s.seconds)/60).round();
    final reps=controller.sessions.fold<int>(0,(sum,s)=>sum+s.reps);
    final name=controller.profile.name.split(' ').first;
    return RefreshIndicator(onRefresh:controller.reload,child:ListView(padding:const EdgeInsets.fromLTRB(21,16,21,25),children:[
      Text('MONDAY ENERGY, EVERY DAY'.toUpperCase(),style:const TextStyle(color:Ink.lime,fontSize:10,fontWeight:FontWeight.w800,letterSpacing:2)),const SizedBox(height:7),Text('Keep moving, $name.',style:Theme.of(context).textTheme.headlineMedium),const SizedBox(height:7),const Text('Small sessions. Meaningful progress.',style:TextStyle(color:Ink.muted)),const SizedBox(height:24),
      Container(height:220,decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF334D39),Color(0xFF182824),Color(0xFF13202B)],begin:Alignment.topLeft,end:Alignment.bottomRight),borderRadius:BorderRadius.circular(26)),child:Stack(children:[
        Positioned(right:-16,top:0,child:Icon(Icons.accessibility_new_rounded,size:220,color:Ink.lime.withValues(alpha:0.19))),
        Padding(padding:const EdgeInsets.all(23),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Pill('YOUR TRAINING SPACE'),const SizedBox(height:17),const Text('BUILT FOR\nYOUR NEXT REP.',style:TextStyle(fontSize:28,height:1.05,fontWeight:FontWeight.w900,letterSpacing:-1)),const Spacer(),Align(alignment:Alignment.centerLeft,child:ElevatedButton.icon(onPressed:()=>controller.navigate(2),icon:const Icon(Icons.arrow_forward_rounded),label:const Text('Open camera preview')))])),
      ])),const SizedBox(height:27),
      SectionHeader(title:'Your activity',trailing:'View insights',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ProgressScreen(controller:controller)))),
      Row(children:[MetricTile(label:'Sessions',value:'$completed',icon:Icons.local_fire_department_outlined),const SizedBox(width:10),MetricTile(label:'Minutes',value:'$minutes',icon:Icons.timer_outlined),const SizedBox(width:10),MetricTile(label:'Logged reps',value:'$reps',icon:Icons.repeat_rounded)]),
      const SizedBox(height:27),const SectionHeader(title:'Discover your rhythm'),
      Row(children:[Expanded(child:_FeatureCard(title:'Explore exercises',subtitle:'Find your movement',icon:Icons.directions_run_rounded,color:Ink.lavender,onTap:()=>controller.navigate(1))),const SizedBox(width:10),Expanded(child:_FeatureCard(title:'Find a plan',subtitle:'Build your routine',icon:Icons.auto_awesome_outlined,color:Ink.coral,onTap:()=>controller.navigate(3)))]),
      const SizedBox(height:25),Panel(child:Row(children:[const Icon(Icons.info_outline,color:Ink.lime),const SizedBox(width:11),const Expanded(child:Text('Pose-based coaching is in development. All session counts currently come from manual entries.',style:TextStyle(fontSize:12,color:Ink.muted,height:1.5)))])),
    ]));
  }
}

class _FeatureCard extends StatelessWidget {
  final String title,subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _FeatureCard({required this.title,required this.subtitle,required this.icon,required this.color,required this.onTap});
  @override Widget build(BuildContext context)=>InkWell(onTap:onTap,borderRadius:BorderRadius.circular(24),child:Container(height:154,padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:Ink.surface,borderRadius:BorderRadius.circular(24)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:color,size:30),const Spacer(),Text(title,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:15)),const SizedBox(height:4),Text(subtitle,style:const TextStyle(fontSize:11,color:Ink.muted))])));
}
