import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/example_provider.dart';
import 'primary_button.dart';
import 'custom_text_field.dart';
import 'loading_indicator.dart';
import 'error_message_widget.dart';
import 'empty_state_widget.dart';

class RiverpodVerificationScreen extends ConsumerStatefulWidget {
  const RiverpodVerificationScreen({super.key});

  @override
  ConsumerState<RiverpodVerificationScreen> createState() => _RiverpodVerificationScreenState();
}

class _RiverpodVerificationScreenState extends ConsumerState<RiverpodVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _textController = TextEditingController();
  bool _showError = false;
  bool _showEmpty = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = ref.watch(exampleCounterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Widget Verification')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // CustomTextField demo
              CustomTextField(
                label: 'Experience Title',
                hintText: 'Enter movie, book, or activity name',
                controller: _textController,
                prefixIcon: Icons.movie_outlined,
                validator: (value) => value?.isEmpty ?? true ? 'Title is required' : null,
              ),
              const SizedBox(height: 24),

              // PrimaryButton demo
              PrimaryButton(
                label: 'Increment Counter',
                icon: Icons.add,
                isLoading: _isLoading,
                onPressed: () {
                  setState(() => _isLoading = true);
                  Future.delayed(const Duration(seconds: 1), () {
                    ref.read(exampleCounterProvider.notifier).increment();
                    setState(() => _isLoading = false);
                  });
                },
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => ref.read(exampleCounterProvider.notifier).reset(),
                child: const Text('Reset Counter'),
              ),
              const SizedBox(height: 24),

              // Counter display
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Current Count: $count', style: Theme.of(context).textTheme.headlineMedium),
                ),
              ),
              const SizedBox(height: 24),

              // Toggle buttons for error/empty states
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => _showError = !_showError),
                      child: Text(_showError ? 'Hide Error' : 'Show Error'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => _showEmpty = !_showEmpty),
                      child: Text(_showEmpty ? 'Hide Empty' : 'Show Empty'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Conditional displays
              if (_isLoading) const LoadingIndicator(message: 'Processing...'),
              if (_showError)
                ErrorMessageWidget(
                  message: 'Failed to sync experiences. Check your connection.',
                  onRetry: () => setState(() => _showError = false),
                ),
              if (_showEmpty)
                EmptyStateWidget(
                  title: 'No Experiences Yet',
                  description: 'Start tracking your movies, music, and activities!',
                  icon: Icons.movie_filter_outlined,
                  actionLabel: 'Add First Experience',
                  onAction: () {},
                ),
            ],
          ),
        ),
      ),
    );
  }
}