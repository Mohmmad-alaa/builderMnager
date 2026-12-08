import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/error/app_failure.dart';
import '../../domain/entities/building.dart';
import '../providers/buildings_providers.dart';
import 'building_massing_screen.dart';

/// إضافة عمارة: حقلان فقط (الاسم وعدد الطوابق).
class AddBuildingScreen extends ConsumerStatefulWidget {
  const AddBuildingScreen({super.key});

  @override
  ConsumerState<AddBuildingScreen> createState() => _AddBuildingScreenState();
}

class _AddBuildingScreenState extends ConsumerState<AddBuildingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _floorsController = TextEditingController();
  final _basementsController = TextEditingController();

  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _floorsController.dispose();
    _basementsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);

    try {
      final building = await ref
          .read(buildingsRepositoryProvider)
          .createBuilding(
            name: _nameController.text,
            floorsCount: int.parse(_floorsController.text),
            basementsCount: int.tryParse(_basementsController.text) ?? 0,
          );

      // نُحدّث القائمة قبل الانتقال حتى تكون جاهزة عند الرجوع.
      ref.invalidate(buildingsProvider);

      if (!mounted) return;
      _goToMassing(building);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(messageOf(error))));
    }
  }

  /// انتقال مباشر إلى المجسّم بعد الحفظ، مع استبدال شاشة الإضافة
  /// حتى لا يعود المستخدم إليها بالزر الخلفي.
  void _goToMassing(Building building) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => BuildingMassingScreen(building: building),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.addBuilding)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppStrings.addBuilding,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    maxLength: 120,
                    decoration: const InputDecoration(
                      labelText: AppStrings.buildingName,
                      prefixIcon: Icon(Icons.domain_rounded),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return AppStrings.requiredField;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _floorsController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onFieldSubmitted: (_) => _save(),
                    decoration: const InputDecoration(
                      labelText: AppStrings.floorsCount,
                      prefixIcon: Icon(Icons.stairs_rounded),
                      helperText: AppStrings.floorsHelper,
                    ),
                    validator: (value) {
                      final floors = int.tryParse(value ?? '');
                      if (floors == null) return AppStrings.invalidNumber;
                      if (floors < 1) return AppStrings.floorsMustBePositive;
                      if (floors > 100) return AppStrings.floorsTooMany;
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _basementsController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onFieldSubmitted: (_) => _save(),
                    decoration: const InputDecoration(
                      labelText: AppStrings.basementsCount,
                      prefixIcon: Icon(Icons.layers_rounded),
                      helperText: AppStrings.basementsHelper,
                    ),
                    validator: (value) {
                      // الحقل اختياري: الفراغ يعني بلا أقبية.
                      if (value == null || value.trim().isEmpty) return null;
                      final basements = int.tryParse(value);
                      if (basements == null) return AppStrings.invalidNumber;
                      if (basements > 20) return AppStrings.basementsTooMany;
                      return null;
                    },
                  ),
                  const SizedBox(height: 28),
                  FilledButton(
                    onPressed: _isSaving ? null : _save,
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : const Text(AppStrings.save),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
