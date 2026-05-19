import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/user_profile_provider.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/gradient_button.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _nameCtrl = TextEditingController(text: '');
  final _weightCtrl = TextEditingController(text: '70');
  final _ageCtrl = TextEditingController(text: '25');
  String _gender = 'male';
  int _dailyGoalMl = 2500;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _weightCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  void _recalcGoal() {
    final weight = double.tryParse(_weightCtrl.text) ?? 70;
    setState(() {
      _dailyGoalMl = (weight * AppConstants.mlPerKg).round()
          .clamp(AppConstants.minDailyGoalMl, AppConstants.maxDailyGoalMl);
    });
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _showError('Please enter your name');
      return;
    }
    setState(() => _isSaving = true);

    final notifier = ref.read(userProfileProvider.notifier);
    await notifier.updateName(name);
    await notifier.updateWeight(double.tryParse(_weightCtrl.text) ?? 70);
    await notifier.updateDailyGoal(_dailyGoalMl);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyProfileSetupDone, true);
    await prefs.setString('user_gender', _gender);
    await prefs.setInt('user_age', int.tryParse(_ageCtrl.text) ?? 25);

    if (!mounted) return;
    context.go(AppRoutes.home);
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: AppColors.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                _buildHeader(),
                const SizedBox(height: 32),
                _buildNameField(),
                const SizedBox(height: 20),
                _buildGenderSelector(),
                const SizedBox(height: 20),
                _buildAgeField(),
                const SizedBox(height: 20),
                _buildWeightField(),
                const SizedBox(height: 20),
                _buildGoalSection(),
                const SizedBox(height: 36),
                GradientButton(
                  label: "Let's Start Hydrating! 💧",
                  onTap: _save,
                  isLoading: _isSaving,
                  width: double.infinity,
                  height: 58,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('💧', style: TextStyle(fontSize: 48))
            .animate()
            .scale(duration: 500.ms, curve: Curves.elasticOut),
        const SizedBox(height: 12),
        ShaderMask(
          shaderCallback: (b) => AppColors.oceanGradient.createShader(b),
          child: const Text(
            'Set Up\nYour Profile',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.15,
            ),
          ),
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),
        const SizedBox(height: 10),
        Text(
          'Help us personalise your hydration goal',
          style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 15),
        ).animate().fadeIn(delay: 300.ms),
      ],
    );
  }

  Widget _buildNameField() {
    return _FieldCard(
      label: 'Your Name',
      emoji: '👤',
      child: TextField(
        controller: _nameCtrl,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        decoration: _inputDeco('e.g. Alex Smith'),
        textCapitalization: TextCapitalization.words,
      ),
    );
  }

  Widget _buildGenderSelector() {
    return _FieldCard(
      label: 'Gender',
      emoji: '⚧',
      child: Row(
        children: [
          for (final g in ['male', 'female', 'other'])
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _gender = g),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: EdgeInsets.only(right: g == 'other' ? 0 : 8),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: _gender == g ? AppColors.glowGradient : null,
                    color: _gender == g ? null : Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _gender == g
                          ? Colors.transparent
                          : Colors.white.withOpacity(0.1),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    g == 'male' ? '♂ Male' : g == 'female' ? '♀ Female' : '⚧ Other',
                    style: TextStyle(
                      color: _gender == g ? Colors.white : Colors.white54,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAgeField() {
    return _FieldCard(
      label: 'Age',
      emoji: '🎂',
      child: TextField(
        controller: _ageCtrl,
        keyboardType: TextInputType.number,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        decoration: _inputDeco('Your age', suffix: 'years'),
      ),
    );
  }

  Widget _buildWeightField() {
    return _FieldCard(
      label: 'Body Weight',
      emoji: '⚖️',
      child: TextField(
        controller: _weightCtrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: const TextStyle(color: Colors.white, fontSize: 16),
        onChanged: (_) => _recalcGoal(),
        decoration: _inputDeco('Your weight', suffix: 'kg'),
      ),
    );
  }

  Widget _buildGoalSection() {
    return _FieldCard(
      label: 'Daily Water Goal',
      emoji: '🎯',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '$_dailyGoalMl ml',
                style: const TextStyle(
                  color: AppColors.aqua,
                  fontWeight: FontWeight.w800,
                  fontSize: 28,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '/ day',
                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: AppColors.aqua,
              inactiveTrackColor: Colors.white.withOpacity(0.1),
              thumbColor: AppColors.aqua,
              overlayColor: AppColors.aqua.withOpacity(0.2),
              trackHeight: 4,
            ),
            child: Slider(
              value: _dailyGoalMl.toDouble(),
              min: AppConstants.minDailyGoalMl.toDouble(),
              max: AppConstants.maxDailyGoalMl.toDouble(),
              divisions: 55,
              onChanged: (v) => setState(() => _dailyGoalMl = v.round()),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${AppConstants.minDailyGoalMl}ml',
                  style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
              Text('${AppConstants.maxDailyGoalMl}ml',
                  style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '💡 Auto-calculated: ${(double.tryParse(_weightCtrl.text) ?? 70) * AppConstants.mlPerKg ~/ 1}ml based on your weight',
            style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 11),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDeco(String hint, {String suffix = ''}) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
        suffixText: suffix.isEmpty ? null : suffix,
        suffixStyle: const TextStyle(color: AppColors.aqua),
        filled: true,
        fillColor: Colors.white.withOpacity(0.06),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.aqua, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      );
}

class _FieldCard extends StatelessWidget {
  final String label;
  final String emoji;
  final Widget child;

  const _FieldCard({required this.label, required this.emoji, required this.child});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }
}
