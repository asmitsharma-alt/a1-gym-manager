import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/theme/app_theme.dart';
import 'data/models/member.dart';
import 'data/models/plan.dart';
import 'data/models/payment.dart';
import 'data/models/invoice.dart';
import 'data/repositories/plan_repository.dart';
import 'core/providers/app_providers.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // System UI
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF1C1A14),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(MemberAdapter());
  Hive.registerAdapter(PlanAdapter());
  Hive.registerAdapter(PaymentAdapter());
  Hive.registerAdapter(InvoiceAdapter());

  await Hive.openBox<Member>('members');
  await Hive.openBox<Plan>('plans_v2');
  await Hive.openBox<Payment>('payments');
  await Hive.openBox<Invoice>('invoices');
  await Hive.openBox('settings');

  // Seed default plans
  final planRepo = PlanRepository();
  await planRepo.seedDefaults();

  runApp(ProviderScope(child: A1GymApp()));
}

class A1GymApp extends ConsumerWidget {
  const A1GymApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    
    return MaterialApp(
      key: ValueKey(theme),
      title: 'A1 Gym Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const AppShell(),
    );
  }
}
