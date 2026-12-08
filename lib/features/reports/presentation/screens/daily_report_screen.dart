import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/error/app_failure.dart';
import '../../../../core/services/photo_store.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_x.dart';
import '../../../floors/domain/entities/floor.dart';
import '../../domain/entities/daily_report.dart';
import '../../domain/entities/report_input.dart';
import '../../domain/entities/trade.dart';
import '../providers/reports_providers.dart';
import '../widgets/report_photo_strip.dart';
import '../widgets/worker_counter_row.dart';

/// إضافة/تعديل التقرير اليومي.
class DailyReportScreen extends ConsumerStatefulWidget {
  const DailyReportScreen({
    super.key,
    required this.floor,
    required this.date,
    this.existing,
  });

  final Floor floor;

  /// اليوم المحدد من شاشة الطابق (لا يتغيّر داخل الشاشة).
  final DateTime date;

  /// التقرير الموجود، أو null عند الإضافة.
  final DailyReport? existing;

  @override
  ConsumerState<DailyReportScreen> createState() => _DailyReportScreenState();
}

class _DailyReportScreenState extends ConsumerState<DailyReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  final _workDoneFocus = FocusNode();
  final _picker = ImagePicker();
  final _photoStore = const PhotoStore();

  late final TextEditingController _workDoneController;
  late final TextEditingController _notesController;
  late int _progress;
  late Map<Trade, int> _workers;
  late List<String> _photos;

  bool _isSaving = false;
  bool _isPickingPhoto = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;

    _workDoneController = TextEditingController(text: existing?.workDone ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _progress = existing?.progressPercent ?? 0;
    _workers = {
      for (final trade in Trade.values)
        trade: existing?.workersByTrade[trade] ?? 0,
    };
    _photos = existing == null
        ? <String>[]
        : existing.photos.map((photo) => photo.path).toList();
  }

  @override
  void dispose() {
    _workDoneController.dispose();
    _notesController.dispose();
    _scrollController.dispose();
    _workDoneFocus.dispose();
    super.dispose();
  }

  int get _workersTotal =>
      _workers.values.fold(0, (total, count) => total + count);

  Future<void> _save() async {
    if (_isSaving) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      // بدون هذا كان الزر يبدو «ميتاً»: رسالة الخطأ قد تكون خارج الشاشة.
      if (_scrollController.hasClients) {
        await _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
      _workDoneFocus.requestFocus();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.fillRequiredFields)),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await ref
          .read(reportsRepositoryProvider)
          .saveReport(
            ReportInput(
              id: widget.existing?.id,
              floorId: widget.floor.id,
              date: widget.date,
              workDone: _workDoneController.text.trim(),
              progressPercent: _progress,
              workers: {
                for (final entry in _workers.entries)
                  if (entry.value > 0) entry.key: entry.value,
              },
              notes: _notesController.text.trim().isEmpty
                  ? null
                  : _notesController.text.trim(),
              photoPaths: _photos,
            ),
          );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.savedSuccessfully)),
      );
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(messageOf(error))));
    }
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.deleteReportQuestion),
        content: const Text(AppStrings.deleteReportHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isSaving = true);
    try {
      await ref.read(reportsRepositoryProvider).deleteReport(existing.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.deletedSuccessfully)),
      );
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(messageOf(error))));
    }
  }

  Future<void> _pickPhoto() async {
    if (_isPickingPhoto) return;
    setState(() => _isPickingPhoto = true);

    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 80,
      );
      if (picked == null) return;

      final stored = await _photoStore.persist(picked.path);
      if (!mounted) return;
      setState(() => _photos = [..._photos, stored]);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(messageOf(error))));
    } finally {
      if (mounted) setState(() => _isPickingPhoto = false);
    }
  }

  void _removePhoto(int index) {
    setState(() => _photos = [..._photos]..removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEditing ? AppStrings.editReport : AppStrings.dailyReport,
            ),
            Text(
              widget.date.fullDateAr,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: AppStrings.delete,
              onPressed: _isSaving ? null : _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _SectionCard(
              icon: Icons.event_rounded,
              title: AppStrings.reportDate,
              child: Row(
                children: [
                  Text(
                    widget.date.fullDateAr,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '(${widget.date.weekdayNameAr})',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              icon: Icons.handyman_rounded,
              title: AppStrings.workDone,
              child: TextFormField(
                controller: _workDoneController,
                focusNode: _workDoneFocus,
                maxLines: 4,
                minLines: 3,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  hintText: 'مثال: صبّة سقف الطابق الأول، تمديد كهرباء…',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return AppStrings.requiredField;
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              icon: Icons.trending_up_rounded,
              title: AppStrings.progressPercent,
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.progressColor(_progress.toDouble()),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$_progress%',
                  style: TextStyle(
                    color: AppColors.onProgressColor(_progress.toDouble()),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              child: Slider(
                value: _progress.toDouble(),
                max: 100,
                divisions: 100,
                label: '$_progress%',
                onChanged: (value) =>
                    setState(() => _progress = value.round()),
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              icon: Icons.groups_rounded,
              title: AppStrings.workersByTrade,
              child: Column(
                children: [
                  for (final trade in Trade.values)
                    WorkerCounterRow(
                      trade: trade,
                      count: _workers[trade] ?? 0,
                      onChanged: (count) =>
                          setState(() => _workers[trade] = count),
                    ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      Text(
                        AppStrings.total,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        AppStrings.workersLabel(_workersTotal),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              icon: Icons.notes_rounded,
              title: AppStrings.notes,
              child: TextFormField(
                controller: _notesController,
                maxLines: 3,
                minLines: 2,
                decoration: const InputDecoration(
                  hintText: 'ملاحظات اختيارية…',
                ),
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              icon: Icons.photo_library_outlined,
              title: AppStrings.photos,
              child: ReportPhotoStrip(
                paths: _photos,
                onAdd: _pickPhoto,
                onRemove: _removePhoto,
                isBusy: _isPickingPhoto,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          // heightFactor: 1 ضروري — بدونه يتمدّد Center لارتفاع الشاشة
          // كاملاً ويسحق نموذج التقرير إلى ارتفاع صفر.
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : const Text(AppStrings.save),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(title, style: theme.textTheme.titleMedium),
                if (trailing != null) ...[const Spacer(), trailing!],
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
