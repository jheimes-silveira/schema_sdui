import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

import 'event_log.dart';

/// Menu lateral 2 da tela de Eventos: log ao vivo do que acontece no device.
class EventLogPanel extends StatelessWidget {
  const EventLogPanel({super.key, required this.controller});

  final EventLogController controller;

  Color _colorFor(EventLogCategory category, TrTheme ds) {
    return switch (category) {
      EventLogCategory.override => ds.colors.tertiary,
      EventLogCategory.trigger => ds.colors.primary,
      EventLogCategory.push => ds.colors.success,
      EventLogCategory.action => ds.colors.secondary,
      EventLogCategory.response => ds.colors.success,
      EventLogCategory.observation => ds.colors.warning,
      EventLogCategory.error => ds.colors.error,
      EventLogCategory.system => ds.colors.onSurfaceVariant,
    };
  }

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final visible = controller.visibleEntries;
        final present = controller.presentCategories;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(total: controller.totalCount, onClear: controller.clear),
            const Divider(height: 1),
            if (present.isNotEmpty)
              _Filters(
                present: present,
                isVisible: controller.isVisible,
                colorFor: (category) => _colorFor(category, ds),
                onToggle: controller.toggleCategory,
              ),
            Expanded(
              child: visible.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Nenhum evento registrado ainda.\n'
                          'Interaja com os eventos ao lado ou com o device.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: ds.colors.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ),
                    )
                  : Scrollbar(
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        itemCount: visible.length,
                        separatorBuilder: (_, _) =>
                            Divider(height: 1, color: ds.colors.outlineVariant),
                        itemBuilder: (context, index) {
                          final entry = visible[index];
                          return RepaintBoundary(
                            child: _LogTile(
                              entry: entry,
                              color: _colorFor(entry.category, ds),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.total, required this.onClear});

  final int total;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 10),
      child: Row(
        children: [
          Icon(Icons.receipt_long_outlined, size: 20, color: ds.colors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Log de eventos',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: ds.colors.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Menu 2 · acontecendo agora',
                  style: TextStyle(
                    fontSize: 11,
                    color: ds.colors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Text(
            '$total',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: ds.colors.onSurfaceVariant,
            ),
          ),
          IconButton(
            tooltip: 'Limpar log',
            iconSize: 18,
            onPressed: onClear,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({
    required this.present,
    required this.isVisible,
    required this.colorFor,
    required this.onToggle,
  });

  final Set<EventLogCategory> present;
  final bool Function(EventLogCategory) isVisible;
  final Color Function(EventLogCategory) colorFor;
  final void Function(EventLogCategory) onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final category in present)
            FilterChip(
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.padded,
              label: Text(category.label),
              selected: isVisible(category),
              selectedColor: colorFor(category).withValues(alpha: 0.18),
              checkmarkColor: colorFor(category),
              labelStyle: TextStyle(
                fontSize: 11,
                color: isVisible(category)
                    ? colorFor(category)
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              onSelected: (_) => onToggle(category),
            ),
        ],
      ),
    );
  }
}

class _LogTile extends StatelessWidget {
  const _LogTile({required this.entry, required this.color});

  final EventLogEntry entry;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                entry.formattedTime,
                style: TextStyle(
                  fontSize: 11,
                  fontFamily: 'monospace',
                  color: ds.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  entry.category.label.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: color,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            entry.title,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: ds.colors.onSurface,
            ),
          ),
          if (entry.detail != null && entry.detail!.isNotEmpty)
            Text(
              entry.detail!,
              style: TextStyle(
                fontSize: 11,
                fontFamily: 'monospace',
                color: ds.colors.onSurfaceVariant,
                height: 1.3,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}
