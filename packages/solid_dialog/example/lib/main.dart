import 'package:flutter/material.dart';
import 'package:solid_dialog/solid_dialog.dart';

void main() {
  runApp(const SolidDialogExampleApp());
}

/// A small gallery that exercises every helper exported by `solid_dialog`.
class SolidDialogExampleApp extends StatelessWidget {
  const SolidDialogExampleApp({super.key});

  static const Color _seed = Color(0xFF346EDB);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Solid Dialog example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seed),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: Brightness.dark,
        ),
      ),
      home: const DialogGalleryPage(),
    );
  }
}

class DialogGalleryPage extends StatefulWidget {
  const DialogGalleryPage({super.key});

  @override
  State<DialogGalleryPage> createState() => _DialogGalleryPageState();
}

class _DialogGalleryPageState extends State<DialogGalleryPage> {
  String _lastResult = 'No dialog opened yet.';

  void _report(String message) {
    if (!mounted) {
      return;
    }
    setState(() => _lastResult = message);
  }

  Future<void> _showConfirm() async {
    final confirmed = await showSolidConfirmDialog(
      context: context,
      title: 'Save changes?',
      message: 'Your changes will be applied immediately.',
      confirmLabel: 'Save',
      cancelLabel: 'Cancel',
    );
    _report(confirmed ? 'Confirmed' : 'Cancelled');
  }

  Future<void> _showDestructiveConfirm() async {
    final confirmed = await showSolidConfirmDialog(
      context: context,
      title: 'Delete this item?',
      message: 'This action cannot be undone.',
      confirmLabel: 'Delete',
      cancelLabel: 'Keep',
      destructive: true,
    );
    _report(confirmed ? 'Deleted' : 'Kept');
  }

  Future<void> _showInfo() async {
    await showSolidInfoDialog(
      context: context,
      title: 'About this demo',
      message:
          'Every dialog uses the same solid card, tone icon, and action '
          'hierarchy. The theme comes from Material 3 by default.',
      closeLabel: 'Got it',
    );
    _report('Info dialog closed');
  }

  Future<void> _showTextInput() async {
    final name = await showSolidTextInputDialog(
      context: context,
      title: 'Rename item',
      label: 'Name',
      initialValue: 'Weekly groceries',
      allowEmpty: false,
      maxLength: 40,
      confirmLabel: 'Rename',
      cancelLabel: 'Cancel',
    );
    _report(name == null ? 'Text input cancelled' : 'Renamed to "$name"');
  }

  Future<void> _showLoading() async {
    _report('Loading…');
    await runWithSolidLoadingDialog<void>(
      context: context,
      message: 'Preparing your export…',
      task: () async {
        await Future<void>.delayed(const Duration(milliseconds: 1200));
      },
    );
    _report('Loading finished');
  }

  Future<void> _showProgress() async {
    final progress = ValueNotifier<SolidDialogProgress?>(
      const SolidDialogProgress(label: 'Preparing…', fraction: 0),
    );
    var cancelled = false;
    try {
      final completed = await runWithSolidProgressDialog<bool>(
        context: context,
        title: 'Backing up',
        progress: progress,
        onCancel: () => cancelled = true,
        task: () async {
          for (var step = 1; step <= 4; step++) {
            await Future<void>.delayed(const Duration(milliseconds: 300));
            if (cancelled) {
              return false;
            }
            progress.value = SolidDialogProgress(
              label: 'Copying files ($step of 4)',
              fraction: step / 4,
            );
          }
          return true;
        },
      );
      _report(completed ? 'Backup finished' : 'Backup cancelled');
    } finally {
      progress.dispose();
    }
  }

  Future<void> _showCustom() async {
    final format = await showSolidDialog<String>(
      context: context,
      builder: (dialogContext) => SolidDialog(
        title: 'Export format',
        message: 'Pick a format for this export.',
        icon: Icons.description_outlined,
        tone: SolidDialogTone.info,
        actions: <SolidDialogAction>[
          SolidDialogAction(
            label: 'Cancel',
            onPressed: (context) => Navigator.of(context).pop(),
          ),
          SolidDialogAction(
            label: 'CSV',
            onPressed: (context) => Navigator.of(context).pop('CSV'),
          ),
          SolidDialogAction(
            label: 'JSON',
            kind: SolidDialogActionKind.primary,
            onPressed: (context) => Navigator.of(context).pop('JSON'),
          ),
        ],
      ),
    );
    _report(format == null ? 'Custom dialog dismissed' : 'Selected $format');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Solid Dialog')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          children: <Widget>[
            Text(
              'Polished, opaque dialogs for Flutter',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Open a dialog to see the shared card, tone icons, action '
              'hierarchy, and keyboard-safe layout.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Last result: $_lastResult'),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: <Widget>[
                FilledButton(
                  onPressed: _showConfirm,
                  child: const Text('Confirm dialog'),
                ),
                FilledButton.tonal(
                  onPressed: _showDestructiveConfirm,
                  child: const Text('Destructive confirmation'),
                ),
                OutlinedButton(
                  onPressed: _showInfo,
                  child: const Text('Info dialog'),
                ),
                OutlinedButton(
                  onPressed: _showTextInput,
                  child: const Text('Text input'),
                ),
                OutlinedButton(
                  onPressed: _showLoading,
                  child: const Text('Loading dialog'),
                ),
                OutlinedButton(
                  onPressed: _showProgress,
                  child: const Text('Progress dialog'),
                ),
                OutlinedButton(
                  onPressed: _showCustom,
                  child: const Text('Custom dialog'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
