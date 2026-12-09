import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'api.dart';
import 'config.dart';
import '../models/data.dart';

class AppController extends ChangeNotifier {
  final ApiClient api = ApiClient();
  bool busy = false;
  bool signedIn = false;
  bool demo = AppConfig.demo;
  bool pro = false;
  bool passwordRecovery = false;
  StreamSubscription<AuthState>? authSubscription;
  bool purchasesConfigured = false;
  String email = '';
  String? selectedPlan;
  ProfileData profile = ProfileData();
  List<Exercise> exercises = DemoData.exercises;
  List<WorkoutTemplate> templates = DemoData.templates;
  List<ActivityEntry> sessions = [];
  int tab = 0;

  void navigate(int next) { tab = next; notifyListeners(); }

  Future<void> init() async {
    if (!demo) {
      exercises = [];
      templates = [];
      authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((state) {
        if (state.event == AuthChangeEvent.passwordRecovery) {
          passwordRecovery = true;
          notifyListeners();
        } else if (state.event == AuthChangeEvent.signedIn && !signedIn &&
            !passwordRecovery && state.session?.user != null) {
          signedIn = true;
          email = state.session!.user.email ?? '';
          _connectServices(state.session!.user.id).then((_) => reload()).catchError((Object error) { debugPrint('Auth callback sync: $error'); });
          notifyListeners();
        }
      });
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        signedIn = true;
        email = user.email ?? '';
        try { await _connectServices(user.id); await reload(); } catch (e) { debugPrint('Startup sync: $e'); }
      }
    }
    notifyListeners();
  }

  Future<void> enterDemo() async {
    demo = true;
    exercises = DemoData.exercises;
    templates = DemoData.templates;
    signedIn = true;
    email = 'demo@thenicsai.local';
    profile = ProfileData(name:'Demo athlete');
    sessions = [];
    pro = false;
    selectedPlan = null;
    notifyListeners();
  }

  Future<void> signIn(String userEmail, String password) async {
    if (demo) throw StateError('Real authentication requires Supabase configuration.');
    busy = true; notifyListeners();
    try {
      final res = await Supabase.instance.client.auth.signInWithPassword(email: userEmail.trim(), password: password);
      if (res.user == null) throw StateError('Sign-in failed');
      signedIn = true; email = res.user!.email ?? userEmail;
      await _connectServices(res.user!.id);
      await reload();
    } finally { busy = false; notifyListeners(); }
  }

  Future<bool> signUp(String userEmail, String password) async {
    if (demo) throw StateError('Real registration requires Supabase configuration.');
    busy = true; notifyListeners();
    try {
      final res = await Supabase.instance.client.auth.signUp(email: userEmail.trim(), password: password, emailRedirectTo: 'thenicsai://auth-callback');
      if (res.session == null) return false; // Email confirmation may be required.
      signedIn = true; email = res.user?.email ?? userEmail;
      await _connectServices(res.user!.id);
      await reload();
      return true;
    } finally { busy = false; notifyListeners(); }
  }

  Future<void> resetPassword(String userEmail) async {
    if (demo) throw StateError('Configure Supabase to send recovery emails.');
    await Supabase.instance.client.auth.resetPasswordForEmail(userEmail.trim(), redirectTo: 'thenicsai://auth-callback');
  }

  Future<void> finishPasswordRecovery(String newPassword) async {
    if (demo) throw StateError('Password recovery is not available in demo mode.');
    await Supabase.instance.client.auth.updateUser(UserAttributes(password: newPassword));
    passwordRecovery = false;
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      signedIn = true;
      email = user.email ?? '';
      await _connectServices(user.id);
      await reload();
    }
    notifyListeners();
  }

  Future<void> _connectServices(String uid) async {
    if (!AppConfig.billingReady) return;
    if (!purchasesConfigured) {
      await Purchases.configure(PurchasesConfiguration(AppConfig.revenueCatPublicKey));
      purchasesConfigured = true;
    }
    await Purchases.logIn(uid);
  }

  Future<void> reload() async {
    if (demo) { notifyListeners(); return; }
    final all = await Future.wait([
      api.request('/v1/profile'),
      api.request('/v1/exercises'),
      api.request('/v1/templates'),
      api.request('/v1/sessions'),
      api.request('/v1/plans'),
      api.request('/v1/billing/status'),
    ]);
    profile = ProfileData.fromJson(Map<String, dynamic>.from(all[0]));
    exercises = (all[1]['items'] as List).map((e) => Exercise.fromJson(Map<String, dynamic>.from(e))).toList();
    templates = (all[2]['items'] as List).map((e) => WorkoutTemplate.fromJson(Map<String, dynamic>.from(e))).toList();
    sessions = (all[3]['items'] as List).map((e) => ActivityEntry.fromJson(Map<String, dynamic>.from(e))).toList();
    final plans = all[4]['items'] as List;
    selectedPlan = plans.isEmpty ? null : '${plans.first['template_id']}';
    pro = all[5]['is_pro'] == true;
    notifyListeners();
  }

  Future<void> saveProfile(ProfileData next) async {
    if (!demo) await api.request('/v1/profile', method:'PUT', body: next.toJson());
    profile = next; notifyListeners();
  }

  Future<void> selectPlan(String planId) async {
    if (!demo) await api.request('/v1/plans', method:'POST', body:{'template_id':planId});
    selectedPlan = planId; notifyListeners();
  }

  Future<void> addSession(String exerciseId, int reps, int seconds) async {
    if (demo) {
      sessions.insert(0, ActivityEntry(id:'demo-${sessions.length+1}', exerciseId:exerciseId, entryMethod:'manual', reps:reps, seconds:seconds, date:DateTime.now()));
    } else {
      final data = await api.request('/v1/sessions', method:'POST', body:{'exercise_id':exerciseId, 'reps':reps, 'duration_seconds':seconds});
      sessions.insert(0, ActivityEntry.fromJson(Map<String, dynamic>.from(data)));
    }
    notifyListeners();
  }

  Future<List<Package>> getOfferings() async {
    if (!purchasesConfigured) return [];
    final offerings = await Purchases.getOfferings();
    return offerings.current?.availablePackages ?? [];
  }

  Future<void> purchase(Package package) async {
    if (!purchasesConfigured) throw StateError('Store billing is not connected.');
    await Purchases.purchase(PurchaseParams.package(package));
    await refreshBilling();
  }

  Future<void> restore() async {
    if (!purchasesConfigured) throw StateError('Store billing is not connected.');
    await Purchases.restorePurchases();
    await refreshBilling();
  }

  Future<void> refreshBilling() async {
    if (demo) return;
    final data = await api.request('/v1/billing/refresh', method:'POST');
    pro = data['is_pro'] == true;
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    if (!demo) await api.request('/v1/account', method:'DELETE');
    await signOut();
  }

  Future<void> signOut() async {
    if (!demo) {
      if (purchasesConfigured) await Purchases.logOut();
      await Supabase.instance.client.auth.signOut();
    }
    passwordRecovery = false;
    signedIn = false; pro = false; selectedPlan = null; sessions = [];
    profile = ProfileData(); tab = 0;
    notifyListeners();
  }

  @override void dispose() { authSubscription?.cancel(); super.dispose(); }
}
