import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/profile.dart';
import '../providers/auth_provider.dart';
import '../services/api_client.dart';
import '../widgets/loading_body.dart';

const _goals = ['LoseWeight', 'BuildMuscle', 'GeneralFitness'];
const _goalLabels = ['Lose Weight', 'Build Muscle', 'General Fitness'];
const _experiences = ['Beginner', 'Experienced'];

class ProfileFormScreen extends StatefulWidget {
  const ProfileFormScreen({super.key});

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ageCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();

  String _goal = _goals[0];
  String _experience = _experiences[0];

  bool _loadingData = true;
  bool _saving = false;
  String? _loadError;
  String _saveError = '';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loadingData = true;
      _loadError = null;
    });
    try {
      final profile = await context.read<AuthProvider>().fetchProfile();
      if (profile != null && mounted) _fillFrom(profile);
    } on ApiException catch (e) {
      if (mounted) setState(() => _loadError = e.message);
    } finally {
      if (mounted) setState(() => _loadingData = false);
    }
  }

  void _fillFrom(Profile p) {
    _ageCtrl.text = p.age.toString();
    _heightCtrl.text = p.heightCm.toString();
    _weightCtrl.text = p.weightKg.toString();
    _goal = p.goal;
    _experience = p.experience;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _saveError = '';
    });
    try {
      await context.read<AuthProvider>().saveProfile({
        'age': int.parse(_ageCtrl.text.trim()),
        'heightCm': int.parse(_heightCtrl.text.trim()),
        'weightKg': double.parse(_weightCtrl.text.trim()),
        'goal': _goal,
        'experience': _experience,
      });
      if (mounted && context.canPop()) context.pop();
    } on ApiException catch (e) {
      if (mounted) setState(() => _saveError = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = context.canPop();
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Profile' : 'Set Up Profile'),
      ),
      body: LoadingBody(
        isLoading: _loadingData,
        error: _loadError,
        onRetry: _loadProfile,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _ageCtrl,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Age'),
                  validator: (v) {
                    final n = int.tryParse(v ?? '');
                    if (n == null || n < 14 || n > 90) return 'Age: 14–90';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _heightCtrl,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Height (cm)'),
                  validator: (v) {
                    final n = int.tryParse(v ?? '');
                    if (n == null || n < 120 || n > 230) return 'Height: 120–230 cm';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _weightCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(labelText: 'Weight (kg)'),
                  validator: (v) {
                    final n = double.tryParse(v ?? '');
                    if (n == null || n < 35 || n > 250) return 'Weight: 35–250 kg';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _goal,
                  decoration: const InputDecoration(labelText: 'Goal'),
                  items: List.generate(
                    _goals.length,
                    (i) => DropdownMenuItem(
                      value: _goals[i],
                      child: Text(_goalLabels[i]),
                    ),
                  ),
                  onChanged: (v) => setState(() => _goal = v!),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _experience,
                  decoration: const InputDecoration(labelText: 'Experience'),
                  items: _experiences
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _experience = v!),
                ),
                if (_saveError.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    _saveError,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.error),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
