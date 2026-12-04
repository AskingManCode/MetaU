import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/meta_u_logo.dart';
import '../widgets/page_header.dart';

class EnConstruccionScreen extends StatelessWidget {
  const EnConstruccionScreen({
    super.key,
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        titleSpacing: 0,
        title: const MetaULogo(),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PageHeader(title: title),
          const SizedBox(height: 16),
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(icon, size: 56, color: AppTheme.accent),
                  const SizedBox(height: 16),
                  Text(
                    '$title en construccion',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Esta seccion estara disponible pronto',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Regresar'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
