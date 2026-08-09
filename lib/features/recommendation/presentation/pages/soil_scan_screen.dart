import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'package:krishinetra/core/theme/app_theme.dart';
import 'package:krishinetra/core/widgets/app_common_widgets.dart';
import 'package:krishinetra/core/widgets/branded_logo_header.dart';
import 'package:krishinetra/core/widgets/radar_pulse_loader.dart';
import 'package:krishinetra/core/widgets/ui_kit.dart';
import 'package:krishinetra/features/auth/domain/models/language_model.dart';
import 'package:krishinetra/features/recommendation/data/gemini_service.dart';
import 'package:krishinetra/features/recommendation/domain/models/soil_models.dart';
import 'package:krishinetra/features/recommendation/presentation/pages/recommendation_report_screen.dart';

/// The "Scan" tab's diagnostic form. Collects an optional crop photo
/// (camera or gallery) plus N/P/K/pH readings and a target crop, then —
/// the moment "Analyze Soil" is tapped — calls [geminiAgriService]
/// automatically and, on success, routes smoothly into
/// [RecommendationReportScreen] via a standard forward push (so the back
/// button returns here to run another scan).
class SoilScanScreen extends StatefulWidget {
  const SoilScanScreen({this.language = LanguageOption.defaultLanguage, super.key});

  final LanguageOption language;

  @override
  State<SoilScanScreen> createState() => _SoilScanScreenState();
}

class _SoilScanScreenState extends State<SoilScanScreen> {
  final TextEditingController _nController = TextEditingController();
  final TextEditingController _pController = TextEditingController();
  final TextEditingController _kController = TextEditingController();
  final TextEditingController _phController = TextEditingController();
  final TextEditingController _cropController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  Uint8List? _pickedImageBytes;
  String? _pickedImageMimeType;
  bool _isPickingImage = false;

  bool _isAnalyzing = false;
  String? _errorMessage;

  final List<FertilizerHistoryEntry> _fertilizerHistory = [];

  bool get _hasCompleteNpk =>
      _nController.text.isNotEmpty &&
      _pController.text.isNotEmpty &&
      _kController.text.isNotEmpty &&
      _phController.text.isNotEmpty;

  bool get _hasPartialNpk =>
      !_hasCompleteNpk &&
      (_nController.text.isNotEmpty ||
          _pController.text.isNotEmpty ||
          _kController.text.isNotEmpty ||
          _phController.text.isNotEmpty);

  // NPK/pH are optional now: a photo alone is enough to run a scan, so
  // the button enables on (a photo) OR (a full set of readings). A
  // half-filled set of readings with no photo is still blocked, since
  // partial numbers with nothing to fall back on would just be guessing.
  bool get _canAnalyze =>
      !_isAnalyzing && (_pickedImageBytes != null || _hasCompleteNpk);

  @override
  void dispose() {
    _nController.dispose();
    _pController.dispose();
    _kController.dispose();
    _phController.dispose();
    _cropController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_isPickingImage) return;
    setState(() => _isPickingImage = true);

    try {
      final XFile? file = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (file == null) return; // user cancelled

      final Uint8List bytes = await file.readAsBytes();

      if (!mounted) return;
      setState(() {
        _pickedImageBytes = bytes;
        _pickedImageMimeType = file.mimeType ?? 'image/jpeg';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not access the ${source == ImageSource.camera ? 'camera' : 'gallery'}: $error';
      });
    } finally {
      if (mounted) setState(() => _isPickingImage = false);
    }
  }

  void _clearImage() {
    setState(() {
      _pickedImageBytes = null;
      _pickedImageMimeType = null;
    });
  }

  Future<void> _runAnalysis() async {
    final bool hasImage = _pickedImageBytes != null;

    if (!hasImage && !_hasCompleteNpk) {
      setState(() {
        _errorMessage = 'Enter all four soil readings, or attach a crop/soil photo to analyze.';
      });
      return;
    }

    if (_hasPartialNpk && !hasImage) {
      setState(() {
        _errorMessage = 'Fill in all four soil readings, or clear them and attach a photo instead.';
      });
      return;
    }

    // Only send NPK/pH to the analyzer when the full set was entered —
    // otherwise leave them null so the photo (image-only flow) drives the
    // analysis instead.
    double? n, p, k, ph;
    if (_hasCompleteNpk) {
      n = double.tryParse(_nController.text);
      p = double.tryParse(_pController.text);
      k = double.tryParse(_kController.text);
      ph = double.tryParse(_phController.text);

      if (n == null || p == null || k == null || ph == null) {
        setState(() => _errorMessage = 'Enter valid numbers for N, P, K, and pH.');
        return;
      }
    }

    setState(() {
      _isAnalyzing = true;
      _errorMessage = null;
    });

    try {
      final SoilHealthAssessment assessment = await geminiAgriService.analyzeSoil(
        n,
        p,
        k,
        ph,
        _cropController.text.trim(),
        imageBytes: _pickedImageBytes,
        imageMimeType: _pickedImageMimeType,
        fertilizerHistory: _fertilizerHistory,
        language: widget.language,
      );

      if (!mounted) return;

      setState(() => _isAnalyzing = false);

      // Smooth forward routing into the report — a standard push keeps
      // the back button returning here for another scan.
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => RecommendationReportScreen(
            assessment: assessment,
            language: widget.language,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isAnalyzing = false;
        _errorMessage = 'Something went wrong analyzing this sample: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const BrandedLogoHeader(subtitle: 'Soil & Crop Scan'),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Enter your latest soil test readings, attach a crop/soil photo, '
            'or both. No soil-test kit? Just a photo is enough to run a scan.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_errorMessage != null) ...[
            AppErrorBanner(message: _errorMessage!),
            const SizedBox(height: AppSpacing.md),
          ],
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _isAnalyzing
                ? const Padding(
                    key: ValueKey('radar'),
                    padding: EdgeInsets.only(bottom: AppSpacing.lg),
                    child: RadarPulseLoader(),
                  )
                : const SizedBox.shrink(key: ValueKey('no-radar')),
          ),
          _ImageUploaderSection(
            imageBytes: _pickedImageBytes,
            isBusy: _isPickingImage,
            onCamera: () => _pickImage(ImageSource.camera),
            onGallery: () => _pickImage(ImageSource.gallery),
            onClear: _clearImage,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            _pickedImageBytes != null
                ? 'Soil readings (optional — a photo alone works)'
                : 'Soil readings (fill all four, or attach a photo instead)',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: _NutrientField(
                  label: 'Nitrogen (N)',
                  suffix: 'kg/acre',
                  controller: _nController,
                  onChanged: (_) => setState(() {}),
                  icon: Icons.eco_rounded, // leaf — Nitrogen feeds leafy growth
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _NutrientField(
                  label: 'Phosphorus (P)',
                  suffix: 'kg/acre',
                  controller: _pController,
                  onChanged: (_) => setState(() {}),
                  icon: Icons.local_florist_rounded, // bloom — Phosphorus aids flowering/root
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _NutrientField(
                  label: 'Potassium (K)',
                  suffix: 'kg/acre',
                  controller: _kController,
                  onChanged: (_) => setState(() {}),
                  icon: Icons.terrain_rounded, // soil mound — Potassium
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _NutrientField(
                  label: 'Soil pH',
                  suffix: '0–14',
                  controller: _phController,
                  onChanged: (_) => setState(() {}),
                  icon: Icons.water_drop_rounded, // water drop — pH balance
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _cropController,
            decoration: const InputDecoration(
              labelText: 'Target Crop (optional)',
              hintText: 'e.g. Wheat, Cotton, Rice',
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _FertilizerHistorySection(
            entries: _fertilizerHistory,
            onAdd: _addFertilizerEntry,
            onRemove: _removeFertilizerEntry,
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton(
            onPressed: _canAnalyze ? _runAnalysis : null,
            child: _isAnalyzing ? const AppButtonSpinner() : const Text('Analyze Soil'),
          ),
        ],
      ),
    );
  }

  Future<void> _addFertilizerEntry() async {
    final FertilizerHistoryEntry? entry = await showModalBottomSheet<FertilizerHistoryEntry>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _AddFertilizerSheet(),
    );
    if (entry == null || !mounted) return;
    setState(() => _fertilizerHistory.add(entry));
  }

  void _removeFertilizerEntry(int index) {
    setState(() => _fertilizerHistory.removeAt(index));
  }
}

/// "Camera" / "Gallery" buttons plus a thumbnail preview once a photo has
/// been picked, sitting above the soil reading fields as requested.
class _ImageUploaderSection extends StatelessWidget {
  const _ImageUploaderSection({
    required this.imageBytes,
    required this.isBusy,
    required this.onCamera,
    required this.onGallery,
    required this.onClear,
  });

  final Uint8List? imageBytes;
  final bool isBusy;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text('Crop / Soil Photo', style: textTheme.titleMedium),
            const SizedBox(width: AppSpacing.sm),
            if (imageBytes != null)
              const StatusChip(label: 'Attached', color: AppColors.success, emoji: '📷'),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Attach a leaf, plant, or soil photo for AI disease detection — '
          'or skip the readings below entirely and let the photo alone '
          'drive the analysis.',
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (imageBytes != null) ...[
          ClipRRect(
            borderRadius: AppRadii.cardRadius,
            child: Stack(
              children: [
                Image.memory(
                  imageBytes!,
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  top: AppSpacing.sm,
                  right: AppSpacing.sm,
                  child: Material(
                    color: Colors.black54,
                    shape: const CircleBorder(),
                    child: IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                      onPressed: onClear,
                      tooltip: 'Remove photo',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isBusy ? null : onCamera,
                icon: const Icon(Icons.agriculture_rounded),
                label: const Text('Camera'),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isBusy ? null : onGallery,
                icon: const Icon(Icons.grass_rounded),
                label: const Text('Gallery'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _NutrientField extends StatelessWidget {
  const _NutrientField({
    required this.label,
    required this.suffix,
    required this.controller,
    required this.onChanged,
    this.icon,
  });

  final String label;
  final String suffix;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  /// A small, friendly, rustic icon shown inside the field (e.g. a leaf
  /// for Nitrogen, a soil mound for Potassium) so the four readings feel
  /// like familiar farm concepts rather than lab jargon.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))],
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        prefixIcon: icon == null ? null : Icon(icon, size: 20),
      ),
    );
  }
}

/// "Previously Used Fertilisers (Optional)" — lets the farmer log zero or
/// more past fertilizer applications before scanning. Purely optional
/// context for the recommendation engine; skipping it entirely is the
/// default and requires no action.
class _FertilizerHistorySection extends StatelessWidget {
  const _FertilizerHistorySection({
    required this.entries,
    required this.onAdd,
    required this.onRemove,
  });

  final List<FertilizerHistoryEntry> entries;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Previously Used Fertilisers (Optional)', style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Add any fertilizers you\'ve used recently — this helps explain '
          'your soil result, it doesn\'t change the measured readings above.',
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (int i = 0; i < entries.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.grain_rounded, size: 18, color: AppColors.secondary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(_entrySubtitle(entries[i]), style: textTheme.bodyMedium),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      tooltip: 'Remove',
                      onPressed: () => onRemove(i),
                    ),
                  ],
                ),
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded),
          label: Text(entries.isEmpty ? 'Add Fertilizer' : 'Add Another Fertilizer'),
        ),
      ],
    );
  }

  String _entrySubtitle(FertilizerHistoryEntry entry) {
    final List<String> parts = [entry.name];
    if (entry.quantity != null && entry.quantity!.isNotEmpty) parts.add(entry.quantity!);
    if (entry.date != null) parts.add(_formatDate(entry.date!));
    return parts.join(' · ');
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

/// Bottom sheet for logging one fertilizer: name (required), quantity and
/// date (both optional). Uses only standard Material widgets/pickers —
/// no new dependencies.
class _AddFertilizerSheet extends StatefulWidget {
  const _AddFertilizerSheet();

  @override
  State<_AddFertilizerSheet> createState() => _AddFertilizerSheetState();
}

class _AddFertilizerSheetState extends State<_AddFertilizerSheet> {
  static const List<String> _quickPicks = ['Urea', 'DAP', 'MOP', 'NPK', 'SSP', 'Zinc Sulphate'];

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  DateTime? _selectedDate;

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _submit() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) return;
    final String quantity = _quantityController.text.trim();
    Navigator.of(context).pop(
      FertilizerHistoryEntry(
        name: name,
        quantity: quantity.isEmpty ? null : quantity,
        date: _selectedDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Add Fertilizer', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Fertilizer name', hintText: 'e.g. Urea'),
            textCapitalization: TextCapitalization.words,
            autofocus: true,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final String pick in _quickPicks)
                ActionChip(
                  label: Text(pick),
                  onPressed: () => setState(() => _nameController.text = pick),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _quantityController,
            decoration: const InputDecoration(
              labelText: 'Quantity (optional)',
              hintText: 'e.g. 50 kg',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today_rounded, size: 18),
            label: Text(
              _selectedDate == null
                  ? 'Date used (optional)'
                  : '${_selectedDate!.day.toString().padLeft(2, '0')}/'
                        '${_selectedDate!.month.toString().padLeft(2, '0')}/'
                        '${_selectedDate!.year}',
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Skip'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Add'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
