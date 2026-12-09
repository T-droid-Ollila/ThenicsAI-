import 'package:flutter/material.dart';
import '../core/controller.dart';
import '../core/theme.dart';
import '../models/data.dart';
import '../widgets/common.dart';

class PlanScreen extends StatelessWidget {
  final AppController controller;
  const PlanScreen({super.key,required this.controller});
  @override Widget build(BuildContext context) => ListView(padding:const EdgeInsets.fromLTRB(21,16,21,25),children:[
    heading('Training planner','Build your week',subtitle:'Choose a routine to explore. These templates are illustrative and are not evidence-validated prescriptions.'),const SizedBox(height:23),
    if(controller.selectedPlan!=null)Panel(color:const Color(0xFF26382A),child:Row(children:[const Icon(Icons.verified_outlined,color:Ink.lime),const SizedBox(width:12),Expanded(child:Text('Selected: ${controller.templates.where((p)=>p.id==controller.selectedPlan).map((p)=>p.name).firstOrNull??'Plan'}',style:const TextStyle(fontWeight:FontWeight.w700))),const Pill('ACTIVE')])) ,
    const SizedBox(height:18),
    ...controller.templates.map((t)=>Padding(padding:const EdgeInsets.only(bottom:13),child:_PlanCard(template:t,selected:t.id==controller.selectedPlan,onSelect:() async {try{await controller.selectPlan(t.id);if(context.mounted)showMessage(context,'${t.name} selected. Template only — no automated prescription.');}catch(e){if(context.mounted)showMessage(context,'Could not save plan: $e');}}))),
    const SizedBox(height:17),Panel(child:const Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.shield_outlined,color:Ink.lime),SizedBox(width:10),Expanded(child:Text('Your future personalized planner will use reviewed exercise evidence and your measured ability. Automated sets, reps, and progressions are not yet enabled.',style:TextStyle(color:Ink.muted,fontSize:12,height:1.5)))]))
  ]);
}

class _PlanCard extends StatelessWidget {
  final WorkoutTemplate template;
  final bool selected;
  final VoidCallback onSelect;
  const _PlanCard({required this.template,required this.selected,required this.onSelect});
  @override Widget build(BuildContext context)=>Panel(border:selected?Border.all(color:Ink.lime,width:1.5):null,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[Container(width:56,height:56,alignment:Alignment.center,decoration:BoxDecoration(color:Ink.surfaceLight,borderRadius:BorderRadius.circular(16)),child:Text(template.glyph,style:const TextStyle(color:Ink.lime,fontWeight:FontWeight.w900,fontSize:32))),const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(template.name,style:const TextStyle(fontSize:19,fontWeight:FontWeight.w800)),const SizedBox(height:3),Text(template.tagline,style:const TextStyle(color:Ink.muted,fontSize:12))])),Pill(template.level,color:Ink.lavender)]),
    const SizedBox(height:16),Row(children:[const Icon(Icons.access_time,color:Ink.muted,size:17),const SizedBox(width:6),Text('${template.minutes} min / session',style:const TextStyle(color:Ink.muted,fontSize:12)),const SizedBox(width:17),const Icon(Icons.date_range,color:Ink.muted,size:17),const SizedBox(width:6),Text('${template.weekly} sessions / week',style:const TextStyle(color:Ink.muted,fontSize:12))]),const SizedBox(height:16),
    ...template.days.asMap().entries.map((d)=>Padding(padding:const EdgeInsets.only(bottom:7),child:Row(children:[Container(width:25,height:25,alignment:Alignment.center,decoration:BoxDecoration(color:Ink.surfaceLight,borderRadius:BorderRadius.circular(8)),child:Text('${d.key+1}',style:const TextStyle(fontSize:11,color:Ink.lime,fontWeight:FontWeight.w800))),const SizedBox(width:10),Text(d.value,style:const TextStyle(fontSize:12,color:Ink.white))]))),const SizedBox(height:12),
    SizedBox(width:double.infinity,child:selected?OutlinedButton(onPressed:null,child:const Text('Selected')):ElevatedButton(onPressed:onSelect,child:const Text('Choose this template')))
  ]));
}
