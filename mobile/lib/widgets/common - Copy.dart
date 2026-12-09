import 'package:flutter/material.dart';
import '../core/theme.dart';

class BrandMark extends StatelessWidget {
  final bool compact;
  const BrandMark({super.key, this.compact = false});
  @override Widget build(BuildContext context) => Row(mainAxisSize:MainAxisSize.min,children:[
    Container(width:compact?34:44,height:compact?34:44,alignment:Alignment.center,decoration:BoxDecoration(color:Ink.lime,borderRadius:BorderRadius.circular(14)),child:Icon(Icons.bolt_rounded,size:compact?26:32,color:Ink.background)),
    const SizedBox(width:10),Text('THENICS',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:compact?1.3:1.8,fontSize:compact?19:23)),
    Text('AI',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:1.5,fontSize:compact?19:23,color:Ink.lime))
  ]);
}

class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final Border? border;
  const Panel({super.key,required this.child,this.padding=const EdgeInsets.all(18),this.color,this.border});
  @override Widget build(BuildContext context) => Container(width:double.infinity,padding:padding,decoration:BoxDecoration(color:color??Ink.surface,borderRadius:BorderRadius.circular(24),border:border),child:child);
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? trailing;
  final VoidCallback? onTap;
  const SectionHeader({super.key,required this.title,this.trailing,this.onTap});
  @override Widget build(BuildContext context) => Padding(padding:const EdgeInsets.only(bottom:14),child:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text(title,style:Theme.of(context).textTheme.titleLarge), if(trailing!=null) TextButton(onPressed:onTap,child:Text(trailing!,style:const TextStyle(color:Ink.lime)))]));
}

class Pill extends StatelessWidget {
  final String label;
  final Color color;
  const Pill(this.label,{super.key,this.color=Ink.lime});
  @override Widget build(BuildContext context) => Container(padding:const EdgeInsets.symmetric(horizontal:11,vertical:7),decoration:BoxDecoration(color:color.withValues(alpha:0.13),borderRadius:BorderRadius.circular(100)),child:Text(label,style:TextStyle(color:color,fontSize:11,fontWeight:FontWeight.w700)));
}

class MetricTile extends StatelessWidget {
  final String label,value;
  final IconData icon;
  const MetricTile({super.key,required this.label,required this.value,required this.icon});
  @override Widget build(BuildContext context)=>Expanded(child:Panel(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:Ink.lime,size:19),const SizedBox(height:14),Text(value,style:const TextStyle(fontSize:25,fontWeight:FontWeight.w800)),const SizedBox(height:3),Text(label,style:const TextStyle(color:Ink.muted,fontSize:11))])));
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message),backgroundColor:Ink.surfaceLight,behavior:SnackBarBehavior.floating));
}

Widget heading(String kicker,String title,{String? subtitle}) => Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(kicker.toUpperCase(),style:const TextStyle(color:Ink.lime,fontSize:11,fontWeight:FontWeight.w800,letterSpacing:2)),const SizedBox(height:9),Text(title,style:const TextStyle(fontSize:30,fontWeight:FontWeight.w800,letterSpacing:-1)),if(subtitle!=null)...[const SizedBox(height:8),Text(subtitle,style:const TextStyle(color:Ink.muted,height:1.5))]]);
