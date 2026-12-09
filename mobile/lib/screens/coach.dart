import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../core/controller.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

/// Camera preview only. It does not record, upload, infer poses, or fabricate feedback.
/// Later: plug the Kotlin MediaPipe body-only landmark adapter into this screen.
class CoachScreen extends StatefulWidget {
  final AppController controller;
  const CoachScreen({super.key,required this.controller});
  @override State<CoachScreen> createState()=>_CoachScreenState();
}

class _CoachScreenState extends State<CoachScreen> with WidgetsBindingObserver {
  CameraController? camera;
  bool opening=false;
  String? error;
  String? exerciseId;
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
  @override void didChangeAppLifecycleState(AppLifecycleState state) {
    if(state!=AppLifecycleState.resumed) _stop();
  }
  Future<void> _start() async {
    if(opening||camera!=null)return;
    setState(()=>opening=true);
    try {
      final devices=await availableCameras();
      if(devices.isEmpty)throw Exception('This device has no camera.');
      final chosen=devices.where((d)=>d.lensDirection==CameraLensDirection.front).firstOrNull??devices.first;
      final controller=CameraController(chosen,ResolutionPreset.medium,enableAudio:false);
      await controller.initialize();
      if(!mounted){await controller.dispose();return;}
      setState((){camera=controller;error=null;});
    } catch(e){if(mounted)setState(()=>error='$e');}
    finally{if(mounted)setState(()=>opening=false);}
  }
  void _stop(){final old=camera;camera=null;if(mounted)setState((){});if(old!=null){old.dispose();}}
  @override void dispose(){WidgetsBinding.instance.removeObserver(this);camera?.dispose();super.dispose();}

  Future<void> _manualLog() async {
    final exercise=exerciseId??widget.controller.exercises.first.id;
    final reps=TextEditingController(text:'8');
    final seconds=TextEditingController(text:'60');
    await showModalBottomSheet<void>(context:context,isScrollControlled:true,showDragHandle:true,backgroundColor:Ink.surface,builder:(sheetContext)=>Padding(padding:EdgeInsets.fromLTRB(22,12,22,MediaQuery.viewInsetsOf(sheetContext).bottom+28),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Log activity manually',style:TextStyle(fontSize:21,fontWeight:FontWeight.w800)),const SizedBox(height:6),const Text('Rep counting from video is not connected yet.',style:TextStyle(color:Ink.muted,fontSize:12)),const SizedBox(height:20),TextField(controller:reps,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Repetitions')),const SizedBox(height:10),TextField(controller:seconds,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Duration (seconds)')),const SizedBox(height:20),SizedBox(width:double.infinity,child:ElevatedButton(onPressed:()async {final r=int.tryParse(reps.text);final s=int.tryParse(seconds.text);if(r==null||s==null||r<0||s<0||r>1000||s>7200){showMessage(sheetContext,'Enter valid values (0–1000 reps, 0–7200 sec).');return;}try{await widget.controller.addSession(exercise,r,s);if(sheetContext.mounted)Navigator.pop(sheetContext);if(mounted)showMessage(context,'Session saved.');}catch(e){if(sheetContext.mounted)showMessage(sheetContext,'Could not save session: $e');}},child:const Text('Save session')))])));
    reps.dispose();seconds.dispose();
  }

  @override Widget build(BuildContext context) {
    if (widget.controller.exercises.isEmpty) {
      return const Center(child:Text('Exercise catalog unavailable. Check your API connection.',style:TextStyle(color:Ink.muted)));
    }
    final chosen=exerciseId??widget.controller.exercises.first.id;
    return ListView(padding:const EdgeInsets.fromLTRB(21,16,21,30),children:[
      heading('Movement studio','Your training space',subtitle:'Preview a live camera feed. Our on-device body-pose model will be connected in a later engineering phase.'),const SizedBox(height:17),
      DropdownButtonFormField<String>(initialValue:chosen,decoration:const InputDecoration(labelText:'Selected exercise'),items:widget.controller.exercises.map((e)=>DropdownMenuItem(value:e.id,child:Text(e.name))).toList(),onChanged:(v)=>setState(()=>exerciseId=v)),const SizedBox(height:16),
      Container(height:390,clipBehavior:Clip.antiAlias,decoration:BoxDecoration(color:const Color(0xFF101923),borderRadius:BorderRadius.circular(26),border:Border.all(color:Ink.surfaceLight)),child:Stack(fit:StackFit.expand,children:[
        if(camera?.value.isInitialized==true)Center(child:AspectRatio(aspectRatio:camera!.value.aspectRatio,child:CameraPreview(camera!))) else const Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.camera_outlined,color:Ink.lime,size:60),SizedBox(height:12),Text('CAMERA OFF',style:TextStyle(fontSize:19,fontWeight:FontWeight.w800,letterSpacing:2)),SizedBox(height:9),Text('No frames are sent to a server.',style:TextStyle(color:Ink.muted,fontSize:12))]),
        const Positioned(left:14,top:15,child:Pill('PREVIEW · NO POSE INFERENCE',color:Ink.coral)),
        if(error!=null)Positioned(bottom:20,left:15,right:15,child:Panel(child:Text(error!,style:const TextStyle(color:Ink.coral,fontSize:12)))),
      ])),const SizedBox(height:17),
      Row(children:[Expanded(child:ElevatedButton.icon(onPressed:opening?null:camera==null?_start:_stop,icon:Icon(camera==null?Icons.videocam_outlined:Icons.stop_circle_outlined),label:Text(opening?'Opening...':camera==null?'Start camera preview':'Stop preview'))),const SizedBox(width:10),IconButton.filledTonal(onPressed:_manualLog,tooltip:'Log manually',icon:const Icon(Icons.edit_note_rounded))]),
      const SizedBox(height:21),Panel(child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Icon(Icons.lock_outline,color:Ink.lime),SizedBox(width:9),Text('Privacy by design',style:TextStyle(fontWeight:FontWeight.w700))]),SizedBox(height:7),Text('Camera frames are displayed locally. This MVP does not upload, record, or analyze video. True repetition counting and coaching require validated pose inference integration.',style:TextStyle(fontSize:12,color:Ink.muted,height:1.5))]))
    ]);
  }
}
