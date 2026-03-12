import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../data/models/member.dart';
import '../../data/models/payment.dart';
import '../../data/models/plan.dart';
import '../../shared/widgets/gold_button.dart';

class AddMemberScreen extends ConsumerStatefulWidget {
  final Member? editMember;
  const AddMemberScreen({super.key, this.editMember});

  @override
  ConsumerState<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends ConsumerState<AddMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _amountCtrl;
  late TextEditingController _notesCtrl;
  String? _selectedPlanId;
  DateTime _joinDate = DateTime.now();
  DateTime _expiryDate = DateTime.now().add(Duration(days: 30));
  String? _photoPath;

  bool get isEditing => widget.editMember != null;

  @override
  void initState() {
    super.initState();
    final m = widget.editMember;
    _nameCtrl = TextEditingController(text: m?.name ?? '');
    _phoneCtrl = TextEditingController(text: m?.phone ?? '');
    _addressCtrl = TextEditingController(text: m?.address ?? '');
    _amountCtrl = TextEditingController(text: m?.amount.toStringAsFixed(0) ?? '');
    _notesCtrl = TextEditingController(text: m?.notes ?? '');
    _photoPath = m?.photoPath;
    if (m != null) {
      _joinDate = m.joinDate;
      _expiryDate = m.expiryDate;
      // We will set _selectedPlanId in build after plans are loaded
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 8),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade700, borderRadius: BorderRadius.circular(2))),
            SizedBox(height: 16),
            ListTile(
              leading: Icon(Icons.photo_camera, color: AppColors.primary),
              title: Text('Take Photo'),
              onTap: () async {
                Navigator.pop(context);
                final picked = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 80);
                if (picked != null) setState(() => _photoPath = picked.path);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library, color: AppColors.primary),
              title: Text('Choose from Gallery'),
              onTap: () async {
                Navigator.pop(context);
                final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
                if (picked != null) setState(() => _photoPath = picked.path);
              },
            ),
            if (_photoPath != null)
              ListTile(
                leading: Icon(Icons.delete, color: AppColors.error),
                title: Text('Remove Photo', style: TextStyle(color: AppColors.error)),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _photoPath = null);
                },
              ),
            SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context, bool isJoin) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isJoin ? _joinDate : _expiryDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: AppColors.backgroundDark,
              surface: AppColors.cardDark,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isJoin) {
          _joinDate = picked;
          _recalculateExpiry(ref.read(plansProvider));
        } else {
          _expiryDate = picked;
        }
      });
    }
  }

  void _recalculateExpiry(List<Plan> plans) {
    if (_selectedPlanId == null) return;
    final plan = plans.firstWhere((p) => p.id == _selectedPlanId, orElse: () => plans.first);
    
    setState(() {
      if (plan.durationUnit == 'days') {
        _expiryDate = _joinDate.add(Duration(days: plan.durationValue));
      } else {
        _expiryDate = DateTime(_joinDate.year, _joinDate.month + plan.durationValue, _joinDate.day);
      }
    });
  }

  void _onPlanChanged(String? planId, List<Plan> plans) {
    if (planId == null) return;
    final plan = plans.firstWhere((p) => p.id == planId, orElse: () => plans.first);
    
    setState(() {
      _selectedPlanId = planId;
      _amountCtrl.text = plan.amount.toStringAsFixed(0);
    });
    _recalculateExpiry(plans);
  }

  void _save(List<Plan> plans) {
    if (!_formKey.currentState!.validate()) return;

    final selectedPlan = plans.firstWhere((p) => p.id == _selectedPlanId, orElse: () => plans.first);

    final member = Member(
      id: widget.editMember?.id ?? Uuid().v4(),
      name: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      plan: selectedPlan.name,
      amount: double.tryParse(_amountCtrl.text) ?? 0,
      joinDate: _joinDate,
      expiryDate: _expiryDate,
      notes: _notesCtrl.text.trim(),
      photoPath: _photoPath,
    );

    if (isEditing) {
      ref.read(membersProvider.notifier).update(member);
    } else {
      ref.read(membersProvider.notifier).add(member);
      if (member.amount > 0) {
        final payment = Payment(
          id: Uuid().v4(),
          memberId: member.id,
          memberName: member.name,
          amount: member.amount,
          date: member.joinDate,
          description: '${member.plan} Membership',
          status: 'paid',
        );
        ref.read(paymentsProvider.notifier).add(payment);
      }
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final plans = ref.watch(plansProvider);
    
    if (_selectedPlanId == null && plans.isNotEmpty) {
      if (isEditing) {
        final match = plans.where((p) => p.name == widget.editMember?.plan).firstOrNull;
        _selectedPlanId = match?.id ?? plans.first.id;
      } else {
        _selectedPlanId = plans.first.id;
        // Schedule auto-fill for new member init
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _amountCtrl.text.isEmpty) _onPlanChanged(_selectedPlanId, plans);
        });
      }
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.primary.withValues(alpha: 0.1))),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.transparent),
                      child: Icon(Icons.arrow_back, color: AppColors.primary),
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(isEditing ? 'Edit Member' : 'Add New Member',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
                  Spacer(),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Text('A1 PREMIUM', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primary, letterSpacing: 1.5)),
                  ),
                ],
              ),
            ),

            // Form
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: EdgeInsets.all(24),
                  children: [
                    // ── Photo Picker ──
                    Center(
                      child: GestureDetector(
                        onTap: _pickPhoto,
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 52,
                              backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                              backgroundImage: _photoPath != null ? FileImage(File(_photoPath!)) : null,
                              child: _photoPath == null
                                  ? Icon(Icons.person, size: 48, color: AppColors.primary)
                                  : null,
                            ),
                            Positioned(
                              bottom: 2, right: 2,
                              child: Container(
                                width: 28, height: 28,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.backgroundDark, width: 2),
                                ),
                                child: Icon(Icons.camera_alt, size: 14, color: AppColors.backgroundDark),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    Center(
                      child: Text('Tap to add photo (optional)',
                        style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                    ),

                    SizedBox(height: 28),

                    // Personal Info
                    _SectionHeader(icon: Icons.person, label: 'PERSONAL INFORMATION'),
                    SizedBox(height: 12),
                    _buildField('Full Name', _nameCtrl, 'e.g. Alexander Sterling'),
                    SizedBox(height: 12),
                    _buildField('Phone Number', _phoneCtrl, '+91 98765 43210', type: TextInputType.phone),
                    SizedBox(height: 12),
                    _buildMultiLine('Address', _addressCtrl, 'Enter residential address'),

                    SizedBox(height: 32),

                    // Membership Details
                    _SectionHeader(icon: Icons.card_membership, label: 'MEMBERSHIP DETAILS'),
                    SizedBox(height: 12),
                    _buildLabel('Plan Type'),
                    SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedPlanId,
                      items: plans.map((p) => DropdownMenuItem(
                        value: p.id, 
                        child: Text('${p.name} (₹${p.amount.toInt()} / ${p.durationLabel})')
                      )).toList(),
                      onChanged: (v) => _onPlanChanged(v, plans),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.04),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade700)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade700)),
                      ),
                      dropdownColor: AppColors.cardDark,
                    ),
                    SizedBox(height: 12),
                    _buildLabel('Amount Paid'),
                    SizedBox(height: 8),
                    TextFormField(
                      controller: _amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        prefixText: '₹ ',
                        prefixStyle: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
                        hintText: '0',
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _buildDateField('Join Date', _joinDate, true)),
                        SizedBox(width: 12),
                        Expanded(child: _buildDateField('Expiry Date', _expiryDate, false)),
                      ],
                    ),

                    SizedBox(height: 32),

                    // Notes
                    _SectionHeader(icon: Icons.edit_note, label: 'ADDITIONAL NOTES'),
                    SizedBox(height: 12),
                    _buildMultiLine('Notes', _notesCtrl, 'Dietary restrictions, medical history, or goals...', maxLines: 4),

                    SizedBox(height: 32),
                  ],
                ),
              ),
            ),

            // Footer
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.primary.withValues(alpha: 0.1))),
              ),
              child: Column(
                children: [
                  GoldButton(
                    label: isEditing ? 'UPDATE MEMBER' : 'SAVE MEMBER',
                    icon: Icons.how_to_reg,
                    onPressed: () => _save(plans),
                  ),
                  SizedBox(height: 12),
                  Text("By saving, you agree to the gym's terms and privacy policy.",
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted), textAlign: TextAlign.center),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(text,
    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary));

  Widget _buildField(String label, TextEditingController ctrl, String hint, {TextInputType type = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        SizedBox(height: 8),
        TextFormField(
          controller: ctrl,
          keyboardType: type,
          decoration: InputDecoration(hintText: hint),
          validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
        ),
      ],
    );
  }

  Widget _buildMultiLine(String label, TextEditingController ctrl, String hint, {int maxLines = 2}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        SizedBox(height: 8),
        TextFormField(
          controller: ctrl,
          maxLines: maxLines,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }

  Widget _buildDateField(String label, DateTime date, bool isJoin) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        SizedBox(height: 8),
        GestureDetector(
          onTap: () => _pickDate(context, isJoin),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade700),
            ),
            child: Row(
              children: [
                Expanded(child: Text(
                  '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}',
                  style: TextStyle(fontSize: 14),
                )),
                Icon(Icons.calendar_today, size: 18, color: AppColors.textMuted),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;
  const _SectionHeader({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        SizedBox(width: 8),
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary.withValues(alpha: 0.8), letterSpacing: 1.5)),
      ],
    );
  }
}

