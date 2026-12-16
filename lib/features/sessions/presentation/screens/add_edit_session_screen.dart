import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../experiences/domain/providers/experience_providers.dart';
import '../../data/models/session_log_model.dart';
import '../../domain/providers/session_providers.dart';

class AddEditSessionScreen extends ConsumerStatefulWidget {
  final String? sessionId;      
  final String? experienceId;   
  const AddEditSessionScreen({super.key, this.sessionId, this.experienceId});

  @override
  ConsumerState<AddEditSessionScreen> createState() => _AddEditSessionScreenState();
}

class _AddEditSessionScreenState extends ConsumerState<AddEditSessionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _durationController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _date = DateTime.now();
  int? _moodRating;
  String? _selectedExperienceId;
  bool _isSubmitting = false;

  bool get isEditing => widget.sessionId != null;
  bool get experienceLocked => widget.experienceId != null || isEditing;

  @override
  void initState() {
    super.initState();
    _selectedExperienceId = widget.experienceId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(experienceNotifierProvider).experiences.isEmpty) {
        ref.read(experienceNotifierProvider.notifier).fetchExperiences();
      }
      if (isEditing) _loadExisting();
    });
  }

  void _loadExisting() {
    final list = ref.read(sessionNotifierProvider).sessions;
    SessionLogModel? session;
    for (final s in list) {
      if (s.id == widget.sessionId) { session = s; break; }
    }
    if (session == null) return;
    _date = DateTime.tryParse(session.sessionDate) ?? DateTime.now();
    _moodRating = session.moodRating;
    _selectedExperienceId = session.experienceId;
    _durationController.text = session.durationMinutes?.toString() ?? '';
    _notesController.text = session.notes ?? '';
    setState(() {});
  }

  @override
  void dispose() {
    _durationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _formatDateForBackend(DateTime d) {
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) return;
    setState(() => _isSubmitting = true);

    final int? duration = _durationController.text.trim().isEmpty
        ? null
        : int.tryParse(_durationController.text.trim());
    final String? notes = _notesController.text.trim().isEmpty
        ? null
        : _notesController.text.trim();

    final notifier = ref.read(sessionNotifierProvider.notifier);
    final bool success = isEditing
        ? await notifier.updateSession(
            id: widget.sessionId!,
            sessionDate: _formatDateForBackend(_date),
            durationMinutes: duration,
            moodRating: _moodRating,
            notes: notes,
          )
        : await notifier.createSession(
            experienceId: _selectedExperienceId!,
            sessionDate: _formatDateForBackend(_date),
            durationMinutes: duration,
            moodRating: _moodRating,
            notes: notes,
          );

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isEditing ? 'Session updated' : 'Session logged')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? Colors.grey.shade300 : Colors.grey.shade700;
    final moodColor = isDark ? Colors.pink.shade300 : Colors.pink.shade700;
    final experiences = ref.watch(experienceNotifierProvider).experiences;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Session' : 'Log Session')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!experienceLocked) ...[
                DropdownButtonFormField<String?>(
                  initialValue: _selectedExperienceId,
                  decoration: const InputDecoration(),
                  validator: (value) => value == null ? 'Experience is required' : null,
                  items: experiences
                      .map((e) => DropdownMenuItem(value: e.id, child: Text(e.title)))
                      .toList(),
                  onChanged: (value) => setState(() => _selectedExperienceId = value),
                ),
                const SizedBox(height: 8),
                Text('Experience', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 16),
              ],

              Text('Session Date', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.event_outlined),
                label: Text(_formatDateForBackend(_date)),
              ),
              const SizedBox(height: 16),

              CustomTextField(
                label: 'Duration in minutes (Optional)',
                hintText: 'e.g., 120',
                controller: _durationController,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  final parsed = int.tryParse(value.trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Duration must be a positive whole number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              Text('Mood Rating (Optional)', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 4),
              Row(
                children: [
                  for (int i = 1; i <= 5; i++)
                    IconButton(
                      icon: Icon(
                        i <= (_moodRating ?? 0) ? Icons.favorite : Icons.favorite_border,
                        color: moodColor,
                      ),
                      onPressed: () => setState(() {
                        _moodRating = (_moodRating == i) ? null : i;
                      }),
                    ),
                  if (_moodRating != null)
                    Text('$_moodRating/5', style: TextStyle(color: labelColor)),
                ],
              ),
              const SizedBox(height: 16),

              CustomTextField(
                label: 'Notes (Optional)',
                hintText: 'What made this session memorable?',
                controller: _notesController,
                maxLines: 4,
                validator: (value) {
                  if (value != null && value.length > 1000) {
                    return 'Notes must not exceed 1000 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              PrimaryButton(
                label: isEditing ? 'Update Session' : 'Save Session',
                isLoading: _isSubmitting,
                onPressed: _handleSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}