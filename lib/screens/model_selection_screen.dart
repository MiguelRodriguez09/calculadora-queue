import 'package:flutter/material.dart';

import '../models/queue_models.dart';
import '../widgets/section_header.dart';
import 'input_screen.dart';

class ModelSelectionScreen extends StatelessWidget {
  static const routeName = '/model';

  const ModelSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleccionar modelo'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Modelos de colas',
              subtitle: 'Elige el tipo de sistema para el calculo.',
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.count(
                crossAxisCount: MediaQuery.of(context).size.width > 700 ? 2 : 1,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.3,
                children: [
                  _ModelCard(
                    title: 'M/M/1',
                    subtitle: 'Un servidor, llegadas Poisson, servicio exponencial.',
                    icon: Icons.person_rounded,
                    onTap: () => _goToInput(context, QueueModelType.mm1),
                  ),
                  _ModelCard(
                    title: 'M/M/S',
                    subtitle: 'Multiples servidores con llegadas Poisson.',
                    icon: Icons.groups_rounded,
                    onTap: () => _goToInput(context, QueueModelType.mms),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _goToInput(BuildContext context, QueueModelType model) {
    Navigator.pushNamed(
      context,
      InputScreen.routeName,
      arguments: InputScreenArgs(model: model),
    );
  }
}

class _ModelCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _ModelCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor:
                    Theme.of(context).colorScheme.primary.withOpacity(0.12),
                child: Icon(icon),
              ),
              const SizedBox(height: 16),
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(subtitle),
              const Spacer(),
              Row(
                children: [
                  Text(
                    'Continuar',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
