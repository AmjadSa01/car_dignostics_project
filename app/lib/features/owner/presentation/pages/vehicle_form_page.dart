import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/services/api_client.dart';
import '../../../../core/services/vehicle_service.dart';
import '../../../../shared/widgets/app_controls.dart';

class VehicleFormPage extends StatefulWidget {
  const VehicleFormPage({super.key});

  @override
  State<VehicleFormPage> createState() => _VehicleFormPageState();
}

class _VehicleFormPageState extends State<VehicleFormPage> {
  final _formKey      = GlobalKey<FormState>();
  final _makeCtrl     = TextEditingController();
  final _modelCtrl    = TextEditingController();
  final _yearCtrl     = TextEditingController();
  final _vinCtrl      = TextEditingController();
  final _nickCtrl     = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _makeCtrl.dispose();
    _modelCtrl.dispose();
    _yearCtrl.dispose();
    _vinCtrl.dispose();
    _nickCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final year = int.tryParse(_yearCtrl.text.trim());
      await VehicleService.addVehicle(
        make:       _makeCtrl.text.trim().isEmpty  ? null : _makeCtrl.text.trim(),
        model:      _modelCtrl.text.trim().isEmpty ? null : _modelCtrl.text.trim(),
        modelYear:  year,
        vin:        _vinCtrl.text.trim().isEmpty   ? null : _vinCtrl.text.trim(),
        nickname:   _nickCtrl.text.trim().isEmpty  ? null : _nickCtrl.text.trim(),
      );
      if (!mounted) return;
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.redAccent),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to add vehicle. Try again.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.addVehicle)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field(
              controller: _makeCtrl,
              hint: AppStrings.vehicleMake,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Make is required' : null,
            ),
            const SizedBox(height: 12),
            _field(
              controller: _modelCtrl,
              hint: AppStrings.vehicleModel,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Model is required' : null,
            ),
            const SizedBox(height: 12),
            _field(
              controller: _yearCtrl,
              hint: AppStrings.vehicleYear,
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                final y = int.tryParse(v.trim());
                if (y == null || y < 1980 || y > 2100) return 'Enter a valid year';
                return null;
              },
            ),
            const SizedBox(height: 12),
            _field(controller: _vinCtrl,  hint: AppStrings.vehicleVin),
            const SizedBox(height: 12),
            _field(controller: _nickCtrl, hint: AppStrings.vehicleNickname),
            const SizedBox(height: 24),
            AppPrimaryButton(
              label: _saving ? 'Saving…' : AppStrings.addVehicle,
              onPressed: _saving ? () {} : _save,
            ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF4F5F7),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFAAB3CB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFAAB3CB)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }
}
