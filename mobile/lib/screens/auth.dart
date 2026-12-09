import 'package:flutter/material.dart';
import '../core/controller.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class AuthScreen extends StatefulWidget {
  final AppController controller;
  const AuthScreen({super.key,required this.controller});
  @override State<AuthScreen> createState()=>_AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool register = false;
  bool showPassword = false;
  final email = TextEditingController();
  final password = TextEditingController();
  final formKey = GlobalKey<FormState>();
  @override void dispose(){email.dispose();password.dispose();super.dispose();}

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    try {
      if (register) {
        final loggedIn = await widget.controller.signUp(email.text,password.text);
        if(mounted&&!loggedIn)showMessage(context,'Check your email to confirm your account, then sign in.');
      } else {
        await widget.controller.signIn(email.text,password.text);
      }
    } catch(e) { if(mounted) showMessage(context,e.toString().replaceFirst('Exception: ','')); }
  }

  Future<void> reset() async {
    if(email.text.trim().isEmpty){showMessage(context,'Enter your email address first.');return;}
    try {await widget.controller.resetPassword(email.text);if(mounted)showMessage(context,'If the email exists, a recovery message will arrive.');}
    catch(e){if(mounted)showMessage(context,'Could not request password reset: $e');}
  }

  @override Widget build(BuildContext context) => Scaffold(body:SafeArea(child:SingleChildScrollView(padding:const EdgeInsets.symmetric(horizontal:25,vertical:28),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:500),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    const BrandMark(),const SizedBox(height:36),
    Container(height:180,decoration:BoxDecoration(borderRadius:BorderRadius.circular(30),gradient:const LinearGradient(colors:[Color(0xFF2C413A),Color(0xFF101923)],begin:Alignment.topLeft,end:Alignment.bottomRight)),child:Stack(children:[const Positioned(left:22,top:22,child:Pill('MOVE WITH INTELLIGENCE')),Positioned(right:4,bottom:-42,child:Icon(Icons.directions_run_rounded,size:225,color:Color(0x33BCF36E))),const Positioned(left:22,bottom:24,child:Text('YOUR MOTION.\nYOUR MOMENTUM.',style:TextStyle(fontSize:25,fontWeight:FontWeight.w900,height:1.08,letterSpacing:-0.5)))])),
    const SizedBox(height:31),Text(register?'Create your account':'Welcome back',style:Theme.of(context).textTheme.headlineMedium),const SizedBox(height:8),const Text('Build consistency, explore movement, and track progress.',style:TextStyle(color:Ink.muted)),const SizedBox(height:24),
    if(widget.controller.demo) ...[
      Panel(color:const Color(0xFF273429),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Row(children:[Icon(Icons.visibility_outlined,color:Ink.lime),SizedBox(width:9),Text('Design preview mode',style:TextStyle(fontWeight:FontWeight.w700))]),const SizedBox(height:7),const Text('Login, real billing, and cloud data become active after connecting Supabase and the API.',style:TextStyle(color:Ink.muted,fontSize:12)),const SizedBox(height:16),SizedBox(width:double.infinity,child:ElevatedButton(onPressed:widget.controller.enterDemo,child:const Text('Explore the app demo')))])),
      const SizedBox(height:18),
    ],
    Row(children:[Expanded(child:OutlinedButton(onPressed:()=>setState(()=>register=false),style:OutlinedButton.styleFrom(backgroundColor:!register?Ink.surfaceLight:null),child:const Text('Log in'))),const SizedBox(width:10),Expanded(child:OutlinedButton(onPressed:()=>setState(()=>register=true),style:OutlinedButton.styleFrom(backgroundColor:register?Ink.surfaceLight:null),child:const Text('Sign up')))]),
    const SizedBox(height:18),Form(key:formKey,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('EMAIL ADDRESS',style:TextStyle(color:Ink.muted,fontSize:11,letterSpacing:1.5)),const SizedBox(height:8),TextFormField(controller:email,keyboardType:TextInputType.emailAddress,autocorrect:false,decoration:const InputDecoration(hintText:'you@example.com',prefixIcon:Icon(Icons.alternate_email_rounded)),validator:(value)=>value!=null&&value.contains('@')?null:'Enter a valid email'),
      const SizedBox(height:18),const Text('PASSWORD',style:TextStyle(color:Ink.muted,fontSize:11,letterSpacing:1.5)),const SizedBox(height:8),TextFormField(controller:password,obscureText:!showPassword,decoration:InputDecoration(hintText:'At least 8 characters',prefixIcon:const Icon(Icons.lock_outline_rounded),suffixIcon:IconButton(onPressed:()=>setState(()=>showPassword=!showPassword),icon:Icon(showPassword?Icons.visibility_off_outlined:Icons.visibility_outlined))),validator:(value)=>value!=null&&value.length>=8?null:'Password must contain at least 8 characters'),
      if(!register)Align(alignment:Alignment.centerRight,child:TextButton(onPressed:widget.controller.demo?null:reset,child:const Text('Forgot password?',style:TextStyle(color:Ink.lime)))),
      const SizedBox(height:17),SizedBox(width:double.infinity,child:ElevatedButton(onPressed:widget.controller.demo||widget.controller.busy?null:submit,child:Text(widget.controller.busy?'Working...':register?'Create account':'Log in'))),
    ])),const SizedBox(height:24),const Text('By continuing, you agree to the applicable Terms and Privacy Policy. These must be published before release.',textAlign:TextAlign.center,style:TextStyle(color:Ink.muted,fontSize:11,height:1.5)),
  ])))));
}
