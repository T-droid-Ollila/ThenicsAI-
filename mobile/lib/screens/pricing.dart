import 'package:flutter/material.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/controller.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class PricingScreen extends StatefulWidget {
  final AppController controller;
  const PricingScreen({super.key,required this.controller});
  @override State<PricingScreen> createState()=>_PricingScreenState();
}
class _PricingScreenState extends State<PricingScreen> {
  List<Package> options=[];
  bool loading=false;
  String? message;
  @override void initState(){super.initState();load();}
  Future<void> load() async {
    if(!widget.controller.purchasesConfigured)return;
    setState(()=>loading=true);
    try {options=await widget.controller.getOfferings();}catch(e){message='Could not load Google Play products: $e';}
    if(mounted)setState(()=>loading=false);
  }
  Future<void> buy(Package p) async {
    setState(()=>loading=true);
    try {await widget.controller.purchase(p);if(mounted)showMessage(context,widget.controller.pro?'Pro entitlement confirmed.':'Purchase submitted; entitlement verification pending.');}
    catch(e){if(mounted)showMessage(context,'Purchase not completed: $e');}
    if(mounted)setState(()=>loading=false);
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Membership')),body:ListView(padding:const EdgeInsets.fromLTRB(21,16,21,25),children:[
    heading('Move on your terms','Choose your pace',subtitle:'Transparent pricing and subscriptions managed through Google Play.'),const SizedBox(height:24),
    _Tier(name:'STARTER',price:'Free',subtitle:'Explore the foundation',accent:Ink.lavender,features:const ['Exercise discovery','Workout template previews','Manually logged sessions','Activity history'],current:!widget.controller.pro),const SizedBox(height:15),
    _Tier(name:'THENICS PRO',price:widget.controller.pro?'Active':'Store pricing',subtitle:'For future expanded coaching experiences',accent:Ink.lime,features:const ['Pro membership entitlement','Future premium experience (subject to release)','Store-managed subscription & restoration'],current:widget.controller.pro),
    const SizedBox(height:23),const SectionHeader(title:'Subscribe through Google Play'),
    if(widget.controller.demo||!widget.controller.purchasesConfigured)...[
      const Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Pill('NOT YET CONFIGURED',color:Ink.coral),SizedBox(height:10),Text('No purchase can be made in this preview. Connect RevenueCat, Google Play subscription products, and backend verification to enable live billing.',style:TextStyle(color:Ink.muted,fontSize:12,height:1.5))])),
    ] else if(loading)const Center(child:Padding(padding:EdgeInsets.all(20),child:CircularProgressIndicator())) else if(options.isEmpty)Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('No Google Play offerings available.',style:TextStyle(fontWeight:FontWeight.w700)),const SizedBox(height:8),Text(message??'Create and publish subscription products in Play Console, then link them to RevenueCat offerings.',style:const TextStyle(color:Ink.muted,fontSize:12)),const SizedBox(height:12),TextButton(onPressed:load,child:const Text('Reload offerings'))])) else ...options.map((p)=>Padding(padding:const EdgeInsets.only(bottom:10),child:Panel(child:Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(p.storeProduct.title,style:const TextStyle(fontWeight:FontWeight.w800)),const SizedBox(height:4),Text(p.storeProduct.priceString,style:const TextStyle(color:Ink.lime,fontSize:19,fontWeight:FontWeight.w800))])),ElevatedButton(onPressed:()=>buy(p),child:const Text('Choose'))])))),
    const SizedBox(height:18),const Text('Final price, trial eligibility, renewal terms and cancellation policies are shown by Google Play. Do not charge users for unfinished premium features.',style:TextStyle(fontSize:11,color:Ink.muted,height:1.5)),
  ]));
}

class _Tier extends StatelessWidget {
  final String name,price,subtitle;
  final Color accent;
  final List<String> features;
  final bool current;
  const _Tier({required this.name,required this.price,required this.subtitle,required this.accent,required this.features,required this.current});
  @override
  Widget build(BuildContext context) => Panel(
    color: name == 'THENICS PRO' ? const Color(0xFF223127) : Ink.surface,
    border: Border.all(color: name == 'THENICS PRO'
        ? Ink.lime.withValues(alpha:0.6) : Ink.surfaceLight),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(name,style:TextStyle(color:accent,fontWeight:FontWeight.w900,letterSpacing:1.6)),
            if (current) const Pill('YOUR PLAN'),
          ],
        ),
        const SizedBox(height:10),
        Text(price,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:30)),
        const SizedBox(height:3),
        Text(subtitle,style:const TextStyle(color:Ink.muted,fontSize:12)),
        const SizedBox(height:17),
        ...features.map((f) => Padding(
          padding:const EdgeInsets.only(bottom:10),
          child:Row(children:[
            Icon(Icons.check_circle_outline,color:accent,size:18),
            const SizedBox(width:9),
            Expanded(child:Text(f,style:const TextStyle(fontSize:13))),
          ]),
        )),
      ],
    ),
  );
}

class BillingScreen extends StatefulWidget {
  final AppController controller;
  const BillingScreen({super.key,required this.controller});
  @override State<BillingScreen> createState()=>_BillingScreenState();
}
class _BillingScreenState extends State<BillingScreen> {
  bool loading=false;
  Future<void> action(Future<void> Function() task) async {setState(()=>loading=true);try{await task();if(mounted)showMessage(context,'Subscription details refreshed.');}catch(e){if(mounted)showMessage(context,'Billing request failed: $e');}if(mounted)setState(()=>loading=false);}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Billing & subscriptions')),body:ListView(padding:const EdgeInsets.all(21),children:[
    heading('Membership & billing','Your account',subtitle:'Manage subscription access and restore purchases.'),const SizedBox(height:25),
    Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('CURRENT MEMBERSHIP',style:TextStyle(fontSize:11,color:Ink.muted,letterSpacing:1.5)),const SizedBox(height:8),Text(widget.controller.pro?'ThenicsAI Pro':'Free Starter',style:const TextStyle(fontSize:27,fontWeight:FontWeight.w900)),const SizedBox(height:8),Pill(widget.controller.pro?'Active, server-verified':'No active Pro entitlement',color:widget.controller.pro?Ink.lime:Ink.lavender)])),const SizedBox(height:20),
    if(widget.controller.demo)const Panel(child:Text('Demo mode — billing is not connected and no charges can be made.',style:TextStyle(color:Ink.muted))) else Column(children:[
      SizedBox(width:double.infinity,child:OutlinedButton.icon(onPressed:loading?null:()=>action(widget.controller.refreshBilling),icon:const Icon(Icons.refresh_rounded),label:const Text('Verify subscription status'))),const SizedBox(height:10),SizedBox(width:double.infinity,child:OutlinedButton.icon(onPressed:loading||!widget.controller.purchasesConfigured?null:()=>action(widget.controller.restore),icon:const Icon(Icons.restore_rounded),label:const Text('Restore Google Play purchases'))),
      const SizedBox(height:10),SizedBox(width:double.infinity,child:OutlinedButton.icon(onPressed:()=>launchUrl(Uri.parse('https://play.google.com/store/account/subscriptions'),mode:LaunchMode.externalApplication),icon:const Icon(Icons.open_in_new),label:const Text('Manage in Google Play')))
    ]),const SizedBox(height:26),const Text('Your subscription is charged and managed by Google Play. ThenicsAI does not store payment card numbers.',style:TextStyle(color:Ink.muted,fontSize:12,height:1.5))
  ]));
}
