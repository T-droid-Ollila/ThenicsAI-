import 'package:flutter/material.dart';
import '../core/controller.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'home.dart';
import 'explore.dart';
import 'coach.dart';
import 'plans.dart';
import 'profile.dart';

class MainShell extends StatelessWidget {
  final AppController controller;
  const MainShell({super.key,required this.controller});
  @override Widget build(BuildContext context) {
    final pages=[HomeScreen(controller:controller),ExploreScreen(controller:controller),CoachScreen(controller:controller),PlanScreen(controller:controller),ProfileScreen(controller:controller)];
    return Scaffold(
      appBar:AppBar(toolbarHeight:75,title:const BrandMark(compact:true),actions:[
        if(controller.demo)const Padding(padding:EdgeInsets.only(right:8),child:Center(child:Pill('DEMO',color:Ink.coral))),
        IconButton(tooltip:'Account',onPressed:()=>controller.navigate(4),icon:const CircleAvatar(backgroundColor:Ink.surfaceLight,child:Icon(Icons.person_outline,color:Ink.white))),const SizedBox(width:13)
      ]),
      body:pages[controller.tab],
      bottomNavigationBar:Container(decoration:const BoxDecoration(color:Ink.surface,border:Border(top:BorderSide(color:Ink.surfaceLight))),child:SafeArea(top:false,child:NavigationBar(backgroundColor:Ink.surface,indicatorColor:const Color(0x3343B36E),height:68,selectedIndex:controller.tab,labelBehavior:NavigationDestinationLabelBehavior.alwaysShow,onDestinationSelected:controller.navigate,destinations:const [
        NavigationDestination(icon:Icon(Icons.grid_view_rounded),selectedIcon:Icon(Icons.grid_view_rounded,color:Ink.lime),label:'Home'),
        NavigationDestination(icon:Icon(Icons.explore_outlined),selectedIcon:Icon(Icons.explore,color:Ink.lime),label:'Explore'),
        NavigationDestination(icon:Icon(Icons.sensors_rounded),selectedIcon:Icon(Icons.sensors_rounded,color:Ink.lime),label:'Coach'),
        NavigationDestination(icon:Icon(Icons.calendar_month_outlined),selectedIcon:Icon(Icons.calendar_month,color:Ink.lime),label:'Plans'),
        NavigationDestination(icon:Icon(Icons.person_outline_rounded),selectedIcon:Icon(Icons.person,color:Ink.lime),label:'Profile'),
      ]))),
    );
  }
}
