import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../../theme/app_tokens.dart';
import '../../widgets/editorial/editorial_section_header.dart';
import '../../widgets/menu_lateral_one_header.dart';
import 'ecommerce_cart.dart';
import 'event_catalog.dart';
import 'event_log.dart';
import 'overrides_controller.dart';

/// Menu lateral 1 da tela de Eventos: catálogo de eventos para testar.
///
/// Cada evento é um card com o nome amigável, o nome real de uso no código e
/// um botão de informação que abre o que faz, como usar e onde está.
class EventsCatalogPanel extends StatelessWidget {
  const EventsCatalogPanel({
    super.key,
    required this.groups,
    required this.onRun,
    required this.onResetOverrides,
  });

  final List<EventCatalogGroup> groups;
  final void Function(EventCatalogEntry entry) onRun;
  final VoidCallback onResetOverrides;

  Color _toneColor(EventCatalogTone tone, TrTheme ds) {
    return switch (tone) {
      EventCatalogTone.primary => ds.colors.primary,
      EventCatalogTone.secondary => ds.colors.secondary,
      EventCatalogTone.tertiary => ds.colors.tertiary,
      EventCatalogTone.success => ds.colors.success,
    };
  }

  Future<void> _showInfo(
    BuildContext context,
    EventCatalogEntry entry,
    Color color,
  ) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => _EventInfoDialog(
        entry: entry,
        color: color,
        onRun: () => onRun(entry),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Scrollbar(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                ds.spacing.sm,
                0,
                ds.spacing.sm,
                ds.spacing.md,
              ),
              children: [
                const MenuLateralOneHeader(
                  subtitle: 'Menu 1 · catálogo de eventos do motor',
                ),
                _Header(onReset: onResetOverrides),
                Divider(height: 1, color: ds.colors.outlineVariant),
                for (final group in groups) ...[
                  _GroupHeader(group: group, color: _toneColor(group.tone, ds)),
                  for (final entry in group.entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _EventTile(
                        entry: entry,
                        color: _toneColor(group.tone, ds),
                        onRun: () => onRun(entry),
                        onInfo: () => _showInfo(
                          context,
                          entry,
                          _toneColor(group.tone, ds),
                        ),
                      ),
                    ),
                  SizedBox(height: ds.spacing.sm),
                ],
              ],
            ),
          ),
        ),
        const MenuLateralOneFooter(),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return EditorialSectionHeader(
      eyebrow: '* EVENTOS SDUI',
      titleBefore: 'Eventos para ',
      titleHighlight: 'testar',
      italicHighlight: true,
      subtitle: 'Menu 1 · execute ou veja detalhes',
      trailing: IconButton(
        tooltip: 'Limpar overrides',
        iconSize: 20,
        visualDensity: VisualDensity.compact,
        color: ds.colors.onSurfaceVariant,
        onPressed: onReset,
        icon: const Icon(Icons.restore),
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.group, required this.color});

  final EventCatalogGroup group;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 8),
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
              Expanded(
                child: Text(
                  group.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ds.typography.labelSmall.copyWith(
                    letterSpacing: 0.5,
                    color: color,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: ds.borderRadius.full,
                  border: Border.all(color: ds.colors.outlineVariant),
                ),
                child: Text(
                  '${group.entries.length}',
                  style: ds.typography.labelSmall.copyWith(color: color),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 13, top: 2),
            child: Text(
              group.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: ds.typography.bodySmall.copyWith(
                color: ds.colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({
    required this.entry,
    required this.color,
    required this.onRun,
    required this.onInfo,
  });

  final EventCatalogEntry entry;
  final Color color;
  final VoidCallback onRun;
  final VoidCallback onInfo;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    final radius = ds.borderRadius.md;
    return Material(
      color: ds.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: ds.colors.outlineVariant,
          width: ds.borderWidth,
        ),
      ),
      child: InkWell(
        onTap: onRun,
        borderRadius: radius,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            ds.spacing.xs,
            ds.spacing.xxs,
            2,
            ds.spacing.xxs,
          ),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(entry.icon, size: 15, color: color),
              ),
              SizedBox(width: ds.spacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ds.typography.labelLarge.copyWith(
                        color: ds.colors.onSurface,
                      ),
                    ),
                    Text(
                      entry.codeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ds.typography.labelSmall.copyWith(
                        fontFamily: 'monospace',
                        color: ds.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: ValueKey('info-${entry.id}'),
                tooltip: 'O que este evento faz?',
                iconSize: 18,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: AppSizes.iconButton,
                  minHeight: AppSizes.iconButton,
                ),
                onPressed: onInfo,
                icon: Icon(Icons.info_outline, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventInfoDialog extends StatelessWidget {
  const _EventInfoDialog({
    required this.entry,
    required this.color,
    required this.onRun,
  });

  final EventCatalogEntry entry;
  final Color color;
  final VoidCallback onRun;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return AlertDialog(
      backgroundColor: ds.colors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: ds.borderRadius.lg,
        side: BorderSide(color: ds.colors.outline, width: ds.borderWidth),
      ),
      titlePadding: EdgeInsets.fromLTRB(
        ds.spacing.md,
        ds.spacing.md,
        ds.spacing.md,
        ds.spacing.xs,
      ),
      contentPadding: EdgeInsets.fromLTRB(
        ds.spacing.md,
        0,
        ds.spacing.md,
        ds.spacing.xs,
      ),
      actionsPadding: EdgeInsets.fromLTRB(
        ds.spacing.sm,
        0,
        ds.spacing.sm,
        ds.spacing.sm,
      ),
      title: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(entry.icon, size: 19, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.label,
                  style: ds.typography.titleMedium.copyWith(
                    color: ds.colors.onSurface,
                  ),
                ),
                SelectableText(
                  entry.codeName,
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    color: ds.colors.onSurfaceVariant,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 430),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InfoSection(
                title: 'O que faz no projeto',
                child: Text(
                  entry.whatItDoes,
                  style: ds.typography.bodyMedium.copyWith(
                    color: ds.colors.onSurface,
                  ),
                ),
              ),
              _InfoSection(
                title: 'Como usar',
                child: Text(
                  entry.howToUse,
                  style: ds.typography.bodyMedium.copyWith(
                    color: ds.colors.onSurface,
                  ),
                ),
              ),
              _InfoSection(
                title: 'Onde está',
                child: Column(
                  children: [
                    for (final path in entry.where) _SourceRow(path: path),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TrButton(
          label: 'Fechar',
          variant: TrButtonVariant.ghost,
          onPressed: () => Navigator.of(context).pop(),
        ),
        TrButton(
          label: 'Executar',
          prefix: const TrIcon(TrIcons.play),
          variant: TrButtonVariant.primary,
          onPressed: () {
            Navigator.of(context).pop();
            onRun();
          },
        ),
      ],
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: 11,
                decoration: BoxDecoration(
                  color: ds.colors.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                title.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                  color: ds.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: ds.colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: ds.colors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.description_outlined,
            size: 14,
            color: ds.colors.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: SelectableText(
              path,
              style: TextStyle(
                fontSize: 11,
                fontFamily: 'monospace',
                height: 1.3,
                color: ds.colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cria o runtime que liga o catálogo ao device, ao carrinho e ao log.
EventRuntime buildEventRuntime({
  required SchemaDataController overrides,
  required EventLogController log,
  required CartController cart,
  required ScaffoldMessengerState? messenger,
}) {
  return EventRuntime(
    overrides: overrides,
    log: log,
    cart: cart,
    messenger: messenger,
  );
}
