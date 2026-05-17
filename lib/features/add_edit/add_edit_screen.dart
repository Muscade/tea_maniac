import 'dart:convert';
import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/brand.dart';
import '../../models/tea_bag.dart';
import '../../services/connectivity_service.dart' show connectivityServiceProvider;
import '../../services/functions_service.dart';
import '../../shared/widgets/rating_stars.dart';
import '../../shared/widgets/tag_chip.dart';
import '../auth/auth_providers.dart';
import '../collection/collection_providers.dart';
import '../settings/reference_providers.dart';
import 'image_picker_widget.dart';

class AddEditScreen extends ConsumerStatefulWidget {
  const AddEditScreen({super.key, this.initial});

  final TeaBag? initial;

  @override
  ConsumerState<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends ConsumerState<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _varietyCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _tagCtrl = TextEditingController();

  TeaType _teaType = TeaType.other;
  int _quantity = 1;
  int? _packagingRating;
  int? _tasteRating;
  bool _tasted = false;
  List<String> _tags = [];
  File? _imageFile;
  bool _saving = false;
  bool _isAutoFilling = false;
  bool _isOffline = false;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final tea = widget.initial;
    if (tea != null) {
      _nameCtrl.text = tea.name;
      _brandCtrl.text = tea.brand;
      _varietyCtrl.text = tea.variety ?? '';
      _countryCtrl.text = tea.country ?? '';
      _notesCtrl.text = tea.notes ?? '';
      _teaType = tea.teaType;
      _quantity = tea.quantity;
      _packagingRating = tea.ratings.packaging;
      _tasteRating = tea.ratings.taste;
      _tasted = tea.ratings.tasted;
      _tags = List.from(tea.tags);
    }
    _checkConnectivity();
  }

  Future<void> _checkConnectivity() async {
    final online = await ref.read(connectivityServiceProvider).isOnlineNow;
    if (mounted) setState(() => _isOffline = !online);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _varietyCtrl.dispose();
    _countryCtrl.dispose();
    _notesCtrl.dispose();
    _tagCtrl.dispose();
    super.dispose();
  }

  Future<void> _autoFill() async {
    final file = _imageFile;
    if (file == null) return;
    // Capture context-dependent values before any await.
    final locale =
        Localizations.localeOf(context).languageCode == 'ru' ? 'ru' : 'en';
    setState(() => _isAutoFilling = true);
    try {
      final bytes = await file.readAsBytes();
      final base64Photo = base64Encode(bytes);
      final result = await ref
          .read(functionsServiceProvider)
          .callAutoFill(photoBase64: base64Photo, locale: locale);
      if (!mounted) return;
      if (result == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('AI не ответил — заполните вручную'),
          ),
        );
        return;
      }
      setState(() {
        if (result.name != null) _nameCtrl.text = result.name!;
        if (result.brand != null) _brandCtrl.text = result.brand!;
        if (result.country != null) _countryCtrl.text = result.country!;
        if (result.notes != null) _notesCtrl.text = result.notes!;
        if (result.teaType != null) {
          final matched = TeaType.values.where(
            (t) => t.name == result.teaType,
          );
          if (matched.isNotEmpty) _teaType = matched.first;
        }
        for (final tag in result.tags) {
          if (!_tags.contains(tag)) _tags.add(tag);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Поля заполнены — проверьте и отредактируйте')),
      );
    } on FirebaseFunctionsException catch (e) {
      if (!mounted) return;
      final msg = e.code == 'unavailable'
          ? 'AI требует подключения к сети'
          : 'Ошибка AI — заполните вручную';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ошибка AI — заполните вручную')),
      );
    } finally {
      if (mounted) setState(() => _isAutoFilling = false);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    try {
      final service = ref.read(teaBagServiceProvider);
      final now = DateTime.now();

      if (_isEdit) {
        final updated = widget.initial!.copyWith(
          name: _nameCtrl.text.trim(),
          brand: _brandCtrl.text.trim(),
          variety: _varietyCtrl.text.trim().isEmpty
              ? null
              : _varietyCtrl.text.trim(),
          country: _countryCtrl.text.trim().isEmpty
              ? null
              : _countryCtrl.text.trim(),
          notes:
              _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
          teaType: _teaType,
          quantity: _quantity,
          ratings: TeaBagRatings(
            packaging: _packagingRating,
            taste: _tasteRating,
            tasted: _tasted,
          ),
          tags: _tags,
          updatedAt: now,
        );
        await service.update(updated, newPhoto: _imageFile);
      } else {
        final draft = TeaBag(
          id: '',
          name: _nameCtrl.text.trim(),
          brand: _brandCtrl.text.trim(),
          variety: _varietyCtrl.text.trim().isEmpty
              ? null
              : _varietyCtrl.text.trim(),
          country: _countryCtrl.text.trim().isEmpty
              ? null
              : _countryCtrl.text.trim(),
          notes:
              _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
          teaType: _teaType,
          quantity: _quantity,
          ratings: TeaBagRatings(
            packaging: _packagingRating,
            taste: _tasteRating,
            tasted: _tasted,
          ),
          tags: _tags,
          searchTokens: [],
          createdAt: now,
          updatedAt: now,
          createdBy: '',
          acquisition: const TeaBagAcquisition(),
        );
        await service.add(draft, photo: _imageFile);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEdit ? 'Изменения сохранены' : 'Пакетик добавлен'),
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Редактировать' : 'Добавить пакетик'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ImagePickerWidget(
                imageFile: _imageFile,
                imageUrl: widget.initial?.imageUrl,
                isOffline: _isOffline,
                onImageSelected: (f) => setState(() => _imageFile = f),
              ),
              if (_imageFile != null && !_isEdit) ...[
                const SizedBox(height: 8),
                if (_isAutoFilling)
                  const LinearProgressIndicator()
                else
                  Consumer(
                    builder: (ctx, ref, _) {
                      final isAdmin =
                          ref.watch(isAdminProvider).value ?? false;
                      if (!isAdmin) return const SizedBox.shrink();
                      return FilledButton.icon(
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('Заполнить с AI'),
                        onPressed: _autoFill,
                      );
                    },
                  ),
              ],
              const SizedBox(height: 20),
              _buildRequiredFields(),
              const SizedBox(height: 16),
              _buildTeaTypeSection(),
              const SizedBox(height: 16),
              _buildOptionalFields(),
              const SizedBox(height: 16),
              _buildRatingsSection(),
              const SizedBox(height: 16),
              _buildTagsSection(),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isEdit ? 'Сохранить' : 'Добавить'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRequiredFields() {
    return Column(
      children: [
        TextFormField(
          controller: _nameCtrl,
          decoration: const InputDecoration(
            labelText: 'Название *',
            border: OutlineInputBorder(),
          ),
          validator: (v) =>
              v == null || v.trim().isEmpty ? 'Обязательное поле' : null,
        ),
        const SizedBox(height: 12),
        Autocomplete<Brand>(
          initialValue: TextEditingValue(text: widget.initial?.brand ?? ''),
          displayStringForOption: (b) => b.name,
          optionsBuilder: (v) {
            final brands = ref.read(brandsProvider).value ?? [];
            if (v.text.isEmpty) return const [];
            return brands.where(
              (b) => b.name.toLowerCase().contains(v.text.toLowerCase()),
            );
          },
          onSelected: (b) => _brandCtrl.text = b.name,
          fieldViewBuilder: (context, textController, focusNode, _) {
            textController.addListener(() {
              _brandCtrl.text = textController.text;
            });
            return TextFormField(
              controller: textController,
              focusNode: focusNode,
              decoration: const InputDecoration(
                labelText: 'Бренд *',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Обязательное поле' : null,
            );
          },
        ),
      ],
    );
  }

  Widget _buildTeaTypeSection() {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Тип чая', style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: TeaType.values.map((type) {
            return ChoiceChip(
              label: Text(type.name),
              selected: _teaType == type,
              onSelected: (_) => setState(() => _teaType = type),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildOptionalFields() {
    return Column(
      children: [
        TextFormField(
          controller: _varietyCtrl,
          decoration: const InputDecoration(
            labelText: 'Сорт',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _countryCtrl,
          decoration: const InputDecoration(
            labelText: 'Страна',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Text('Количество:'),
            const SizedBox(width: 12),
            IconButton(
              icon: const Icon(Icons.remove),
              onPressed: _quantity > 0
                  ? () => setState(() => _quantity--)
                  : null,
            ),
            Text('$_quantity', style: Theme.of(context).textTheme.titleMedium),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => setState(() => _quantity++),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _notesCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Заметки',
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildRatingsSection() {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Рейтинги', style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        Row(
          children: [
            const SizedBox(width: 80, child: Text('Упаковка')),
            RatingStars(
              value: _packagingRating,
              interactive: true,
              onChanged: (v) => setState(() => _packagingRating = v),
            ),
          ],
        ),
        Row(
          children: [
            const SizedBox(width: 80, child: Text('Вкус')),
            RatingStars(
              value: _tasteRating,
              interactive: true,
              onChanged: (v) => setState(() => _tasteRating = v),
            ),
          ],
        ),
        CheckboxListTile(
          title: const Text('Пробовал'),
          value: _tasted,
          onChanged: (v) => setState(() => _tasted = v ?? false),
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  Widget _buildTagsSection() {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Теги', style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _tagCtrl,
                decoration: const InputDecoration(
                  hintText: 'Добавить тег…',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onSubmitted: _addTag,
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _addTag(_tagCtrl.text),
            ),
          ],
        ),
        if (_tags.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: _tags
                .map((t) => TagChip(
                      label: t,
                      onDeleted: () =>
                          setState(() => _tags.remove(t)),
                    ))
                .toList(),
          ),
        ],
      ],
    );
  }

  void _addTag(String value) {
    final tag = value.trim().toLowerCase();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() => _tags.add(tag));
      _tagCtrl.clear();
    }
  }
}
