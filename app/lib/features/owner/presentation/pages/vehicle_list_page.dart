import 'package:flutter/material.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/services/api_client.dart';
import '../../../../core/services/vehicle_service.dart';
import '../../../../core/theme/app_design_tokens.dart';

class VehicleListPage extends StatefulWidget {
  const VehicleListPage({super.key});

  @override
  State<VehicleListPage> createState() => _VehicleListPageState();
}

class _VehicleListPageState extends State<VehicleListPage> {
  List<Map<String, dynamic>> _vehicles = [];
  bool _loading = true;
  int? _selectedId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await VehicleService.getVehicles();
      final selId = await VehicleService.getSelectedVehicleId();
      setState(() {
        _vehicles   = data.cast<Map<String, dynamic>>();
        _selectedId = selId ?? (data.isNotEmpty ? data.first['id'] as int? : null);
      });
      if (selId == null && data.isNotEmpty) {
        await VehicleService.setSelectedVehicleId(data.first['id'] as int);
      }
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Failed to load vehicles');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _select(int id) async {
    await VehicleService.setSelectedVehicleId(id);
    setState(() => _selectedId = id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Active vehicle updated')),
    );
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.myVehicles),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              await Navigator.pushNamed(context, '/owner/vehicles/add');
              _load();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _vehicles.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.directions_car_outlined,
                          size: 64, color: AppColors.textMuted),
                      const SizedBox(height: AppSpacing.md),
                      const Text(AppStrings.noVehicles,
                          style: AppTextStyles.bodyMuted),
                      const SizedBox(height: AppSpacing.lg),
                      ElevatedButton.icon(
                        onPressed: () async {
                          await Navigator.pushNamed(
                              context, '/owner/vehicles/add');
                          _load();
                        },
                        icon: const Icon(Icons.add),
                        label: const Text(AppStrings.addVehicle),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: _vehicles.length,
                    itemBuilder: (context, index) {
                      final v        = _vehicles[index];
                      final id       = v['id'] as int?;
                      final isActive = id == _selectedId;
                      final label    = v['nickname'] as String? ??
                          '${v['make'] ?? ''} ${v['model'] ?? ''}'.trim();
                      final year  = v['model_year']?.toString() ?? '';
                      final vin   = v['vin'] as String? ?? '';

                      return Card(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadius.card,
                          side: isActive
                              ? const BorderSide(
                                  color: AppColors.primary, width: 2)
                              : BorderSide.none,
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: isActive
                                ? AppColors.primary.withValues(alpha: 0.12)
                                : AppColors.stroke,
                            child: Icon(
                              Icons.directions_car,
                              color: isActive
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                            ),
                          ),
                          title: Text(
                            label.isEmpty ? 'Vehicle ${index + 1}' : label,
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            [if (year.isNotEmpty) year, if (vin.isNotEmpty) 'VIN: $vin']
                                .join('  •  '),
                            style: AppTextStyles.bodyMuted,
                          ),
                          trailing: isActive
                              ? Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.success.withValues(
                                        alpha: 0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    AppStrings.activeVehicle,
                                    style: TextStyle(
                                      color: AppColors.success,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                )
                              : TextButton(
                                  onPressed: id != null ? () => _select(id) : null,
                                  child: const Text(AppStrings.selectVehicle,
                                      style: TextStyle(fontSize: 12)),
                                ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
