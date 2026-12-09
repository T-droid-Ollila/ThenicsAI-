import 'package:flutter/material.dart';
import '../core/controller.dart';
import '../core/theme.dart';
import '../models/data.dart';
import '../widgets/common.dart';

class ExploreScreen extends StatefulWidget {
  final AppController controller;
  const ExploreScreen({super.key,required this.controller});
  @override State<ExploreScreen> createState()=>_ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String category='All';
  String search='';
  @override Widget build(BuildContext context) {
    final items=widget.controller.exercises.where((e)=>(category=='All'||e.category==category)&&('$search'.isEmpty||e.name.toLowerCase().contains(search.toLowerCase()))).toList();
    final categories=['All',...widget.controller.exercises.map((e)=>e.category).toSet()];
    return ListView(padding:const EdgeInsets.fromLTRB(21,16,21,26),children:[
      heading('Exercise library','Find your movement',subtitle:'Explore bodyweight exercises by target area.'),const SizedBox(height:22),
      TextField(onChanged:(v)=>setState(()=>search=v),decoration:const InputDecoration(prefixIcon:Icon(Icons.search_rounded),hintText:'Search exercises')),
      const SizedBox(height:16),SizedBox(height:45,child:ListView(scrollDirection:Axis.horizontal,children:categories.map((c)=>Padding(padding:const EdgeInsets.only(right:8),child:ChoiceChip(label:Text(c),selected:category==c,onSelected:(_)=>setState(()=>category=c),showCheckmark:false,selectedColor:Ink.lime,labelStyle:TextStyle(color:category==c?Ink.background:Ink.white),backgroundColor:Ink.surface,side:BorderSide.none))).toList())),const SizedBox(height:24),
      ...items.map((e)=>Padding(padding:const EdgeInsets.only(bottom:12),child:InkWell(onTap:()=>showModalBottomSheet(context:context,isScrollControlled:true,backgroundColor:Ink.surface,showDragHandle:true,builder:(_)=>_ExerciseDetail(e:e,controller:widget.controller)),child:Panel(child:Row(children:[Container(width:63,height:66,alignment:Alignment.center,decoration:BoxDecoration(color:Ink.surfaceLight,borderRadius:BorderRadius.circular(16)),child:Text(e.glyph,style:const TextStyle(fontSize:32,color:Ink.lime,fontWeight:FontWeight.w800))),const SizedBox(width:15),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(e.name,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:16)),const SizedBox(height:5),Text('${e.muscleGroup}  ·  ${e.minutes} min',style:const TextStyle(color:Ink.muted,fontSize:11)),const SizedBox(height:7),Pill(e.level,color:e.level=='Beginner'?Ink.lime:Ink.lavender)])),const Icon(Icons.chevron_right_rounded,color:Ink.muted)]))))),
      if(items.isEmpty)const Panel(child:Text('No exercises match this search.',style:TextStyle(color:Ink.muted))),const SizedBox(height:14),const Text('Illustrative exercise catalog — not personalized medical or training advice.',style:TextStyle(color:Ink.muted,fontSize:11)),
    ]);
  }
}

class _ExerciseDetail extends StatelessWidget {
  final Exercise e;
  final AppController controller;
  const _ExerciseDetail({required this.e,required this.controller});
  @override Widget build(BuildContext context)=>SafeArea(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[Text(e.glyph,style:const TextStyle(fontSize:46,color:Ink.lime)),const SizedBox(height:12),Text(e.name,style:Theme.of(context).textTheme.headlineMedium),const SizedBox(height:8),Text(e.description,style:const TextStyle(color:Ink.muted)),const SizedBox(height:14),Wrap(spacing:8,children:[Pill(e.level),Pill(e.category,color:Ink.lavender),Pill('${e.minutes} min',color:Ink.coral)]),const SizedBox(height:25),const Text('Camera-only pose feedback is not yet connected. You can log a completed activity manually.',style:TextStyle(color:Ink.muted,fontSize:12)),const SizedBox(height:22),SizedBox(width:double.infinity,child:ElevatedButton(onPressed:(){Navigator.pop(context);controller.navigate(2);},child:const Text('Open activity workspace')))])));
}
