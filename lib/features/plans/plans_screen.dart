import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../data/models/plan.dart';

class PlansScreen extends ConsumerWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(plansProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.primary.withValues(alpha: 0.1))),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.fitness_center, color: AppColors.primary, size: 22),
                    ),
                    SizedBox(width: 12),
                    Text('A1 GYM', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -1)),
                    Spacer(),
                    IconButton(
                      icon: Icon(Icons.add),
                      onPressed: () => _showAddPlanDialog(context, ref),
                    ),
                  ],
                ),
              ),
            ),

            // Title
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, 32, 24, 0),
                child: Column(
                  children: [
                    Text('Elevate Your\nPerformance',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, height: 1.1, letterSpacing: -0.5)),
                    SizedBox(height: 12),
                    Text('Choose the membership that fits your fitness journey.\nTransparent pricing, no hidden fees.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5)),
                  ],
                ),
              ),
            ),

            // Plan Cards
            SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 32, 16, 0),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index >= plans.length) return null;
                    final plan = plans[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: _PlanCard(plan: plan, onEdit: () => _showEditPlanDialog(context, ref, plan)),
                    );
                  },
                  childCount: plans.length,
                ),
              ),
            ),

            // Custom Enterprise CTA
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 100),
                child: Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    children: [
                      Text('Custom Enterprise Solutions',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      SizedBox(height: 8),
                      Text('Looking for corporate or family memberships? We offer tailored packages for larger groups.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                      SizedBox(height: 16),
                      SizedBox(
                        width: 180,
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9999)),
                            padding: EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: Text('CONTACT SALES', style: TextStyle(fontSize: 12, letterSpacing: 1.5)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddPlanDialog(BuildContext context, WidgetRef ref) {
    _showPlanDialog(context, ref, null);
  }

  void _showEditPlanDialog(BuildContext context, WidgetRef ref, Plan plan) {
    _showPlanDialog(context, ref, plan);
  }

  void _showPlanDialog(BuildContext context, WidgetRef ref, Plan? plan) {
    final nameCtrl = TextEditingController(text: plan?.name ?? '');
    final durationValCtrl = TextEditingController(text: plan?.durationValue.toString() ?? '');
    final amountCtrl = TextEditingController(text: plan?.amount.toStringAsFixed(0) ?? '');
    final descCtrl = TextEditingController(text: plan?.description ?? '');
    final featuresCtrl = TextEditingController(text: plan?.features.join('\n') ?? '');
    String durationUnit = plan?.durationUnit ?? 'months';
    bool isPopular = plan?.isPopular ?? false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppColors.cardDark,
          title: Text(plan == null ? 'Add Plan' : 'Edit Plan'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: InputDecoration(labelText: 'Plan Name')),
                SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: TextField(controller: durationValCtrl, decoration: InputDecoration(labelText: 'Duration'), keyboardType: TextInputType.number),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: durationUnit,
                        items: [
                          DropdownMenuItem(value: 'months', child: Text('Months')),
                          DropdownMenuItem(value: 'days', child: Text('Days')),
                        ],
                        onChanged: (v) => setState(() => durationUnit = v!),
                        decoration: InputDecoration(labelText: 'Unit'),
                        dropdownColor: AppColors.cardDark,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                TextField(controller: amountCtrl, decoration: InputDecoration(labelText: 'Amount', prefixText: '₹'),
                  keyboardType: TextInputType.number),
                SizedBox(height: 12),
                TextField(controller: descCtrl, decoration: InputDecoration(labelText: 'Description (Optional)')),
                SizedBox(height: 12),
                SwitchListTile(
                  title: Text('Popular', style: TextStyle(fontSize: 14)),
                  value: isPopular,
                  activeThumbColor: AppColors.primary,
                  onChanged: (v) => setState(() => isPopular = v),
                  contentPadding: EdgeInsets.zero,
                ),
                SizedBox(height: 12),
                TextField(controller: featuresCtrl,
                  decoration: InputDecoration(labelText: 'Features (one per line)'),
                  maxLines: 4),
              ],
            ),
          ),
          actions: [
            if (plan != null)
              TextButton(
                onPressed: () {
                  ref.read(plansProvider.notifier).delete(plan.id);
                  Navigator.pop(ctx);
                },
                child: Text('Delete', style: TextStyle(color: AppColors.error)),
              ),
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final newPlan = Plan(
                  id: plan?.id ?? Uuid().v4(),
                  name: nameCtrl.text.trim(),
                  durationValue: int.tryParse(durationValCtrl.text) ?? 1,
                  durationUnit: durationUnit,
                  amount: double.tryParse(amountCtrl.text) ?? 0,
                  description: descCtrl.text.trim(),
                  features: featuresCtrl.text.split('\n').where((s) => s.trim().isNotEmpty).toList(),
                  isPopular: isPopular,
                );
                if (plan == null) {
                  ref.read(plansProvider.notifier).add(newPlan);
                } else {
                  ref.read(plansProvider.notifier).update(newPlan);
                }
                Navigator.pop(ctx);
              },
              child: Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final Plan plan;
  final VoidCallback onEdit;
  const _PlanCard({required this.plan, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2A2618), Color(0xFF1A180F)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: plan.isPopular ? AppColors.primary : AppColors.primary.withValues(alpha: 0.1),
          width: plan.isPopular ? 2 : 1,
        ),
        boxShadow: plan.isPopular
          ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.1), blurRadius: 24)]
          : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (plan.isPopular)
            Center(
              child: Container(
                margin: EdgeInsets.only(bottom: 16),
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text('MOST POPULAR',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: AppColors.backgroundDark, letterSpacing: 2)),
              ),
            ),
          Text(
            plan.name.toUpperCase(),
            style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w800,
              color: plan.isPopular ? AppColors.primary : AppColors.textPrimary, letterSpacing: 1),
          ),
          if (plan.description.isNotEmpty) ...[
            SizedBox(height: 4),
            Text(plan.description, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ],
          SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('₹${plan.amount.toInt()}',
                style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, letterSpacing: -1)),
              SizedBox(width: 6),
              Text('/ ${plan.durationLabel}', style: TextStyle(fontSize: 14, color: AppColors.textMuted, fontWeight: FontWeight.w500)),
            ],
          ),
          SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onEdit,
              style: ElevatedButton.styleFrom(
                backgroundColor: plan.isPopular ? AppColors.primary : AppColors.primary.withValues(alpha: 0.1),
                foregroundColor: plan.isPopular ? AppColors.backgroundDark : AppColors.textPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9999)),
                padding: EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text('EDIT PLAN',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
            ),
          ),
          SizedBox(height: 20),
          ...plan.features.map((f) => Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Icon(
                  plan.isPopular ? Icons.verified : Icons.check_circle,
                  color: AppColors.primary, size: 20),
                SizedBox(width: 12),
                Expanded(child: Text(f, style: TextStyle(fontSize: 13, color: plan.isPopular ? AppColors.textPrimary : AppColors.textSecondary, fontWeight: plan.isPopular ? FontWeight.w500 : FontWeight.w400))),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

