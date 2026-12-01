import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../services/excel_service.dart';
import '../services/backup_service.dart';
import '../widgets/app_button.dart';

class BackupScreen extends StatelessWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('BACKUP / EXCEL')),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AppButton(label: 'EXPORT TO EXCEL', icon: Icons.download, onPressed: () async {
          try {
            final bytes = await ExcelService().exportWorkbook();
            await BackupService().saveAndShare(bytes);
            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Excel backup exported')));
          } catch (e) {
            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export failed: $e')));
          }
        }),
        const SizedBox(height: 12),
        AppButton(label: 'IMPORT FROM EXCEL', icon: Icons.upload, onPressed: () async {
          final picked = await FilePicker.pickFiles(
            type: FileType.custom,
            allowedExtensions: ['xlsx'],
          );
          if (picked.isEmpty) return;
          if (!context.mounted) return;
          final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
            title: const Text('Restore this backup?'),
            content: const Text('Are you sure you want to restore this backup?'),
            actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('RESTORE'))],
          ));
          if (ok != true) return;
          try {
            await ExcelService().validateAndRestore(
              await picked.first.readAsBytes(),
            );
            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Backup structure is valid')));
          } catch (e) {
            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
          }
        }),
      ]),
    ),
  );
}
