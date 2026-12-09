import 'package:flutter/material.dart';
import '../core/controller.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class ProgressScreen extends StatelessWidget {
  final AppController controller;
  const ProgressScreen({super.key,required this.controller});
  @override Widget build(BuildContext context) {
    final now=DateTime.now();
    final week=List.generate(7,(i)=>DateTime(now.year,now.month,now.day).subtract(Duration(days:6-i)));
    final values=week.map((d)=>controller.sessions.where((s)=>s.date.year==d.year&&s.date.month==d.month&&s.date.day==d.day).fold<int>(0,(a,b)=>a+b.seconds)~/60).toList();
    final biggest=[1,...values].reduce((a,b)=>a>b?a:b);
    return Scaffold(appBar:AppBar(title:const Text('Your progress')),body:ListView(padding:const EdgeInsets.all(21),children:[
      heading('Progress','Movement adds up',subtitle:'Metrics below reflect manually logged sessions.'),const SizedBox(height:25),Row(children:[MetricTile(label:'Total sessions',value:'${controller.sessions.length}',icon:Icons.stacked_line_chart),const SizedBox(width:10),MetricTile(label:'Total reps',value:'${controller.sessions.fold<int>(0,(a,b)=>a+b.reps)}',icon:Icons.repeat)]),const SizedBox(height:24),const SectionHeader(title:'Last seven days'),
      Panel(child:Column(children:[SizedBox(height:170,child:Row(crossAxisAlignment:CrossAxisAlignment.end,children:List.generate(7,(i)=>Expanded(child:Column(mainAxisAlignment:MainAxisAlignment.end,children:[Text('${values[i]}',style:const TextStyle(fontSize:10,color:Ink.muted)),const SizedBox(height:7),Container(height:8+values[i]/biggest*115,margin:const EdgeInsets.symmetric(horizontal:7),decoration:BoxDecoration(color:i==6?Ink.lime:Ink.lavender.withValues(alpha:0.65),borderRadius:BorderRadius.circular(9))),const SizedBox(height:7),Text(['M','T','W','T','F','S','S'][week[i].weekday-1],style:const TextStyle(color:Ink.muted,fontSize:11))]))))),const SizedBox(height:13),const Text('Minutes of manually recorded activity',style:TextStyle(color:Ink.muted,fontSize:12))])),const SizedBox(height:25),const SectionHeader(title:'Recent sessions'),
      if(controller.sessions.isEmpty)const Panel(child:Column(children:[Icon(Icons.insights_outlined,size:35,color:Ink.muted),SizedBox(height:8),Text('Your activity history starts with your first logged session.',style:TextStyle(color:Ink.muted),textAlign:TextAlign.center)])),
      ...controller.sessions.take(12).map((s)=>Padding(padding:const EdgeInsets.only(bottom:10),child:Panel(child:Row(children:[const CircleAvatar(backgroundColor:Ink.surfaceLight,child:Icon(Icons.fitness_center,color:Ink.lime)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(controller.exercises.where((e)=>e.id==s.exerciseId).map((e)=>e.name).firstOrNull??s.exerciseId,style:const TextStyle(fontWeight:FontWeight.w700)),const SizedBox(height:3),Text('${s.date.toLocal().year}-${s.date.toLocal().month.toString().padLeft(2,'0')}-${s.date.toLocal().day.toString().padLeft(2,'0')} · Manually logged',style:const TextStyle(color:Ink.muted,fontSize:10))])),Text('${s.reps} reps',style:const TextStyle(fontWeight:FontWeight.w700,color:Ink.lime))])))),
    ]));
  }
}
