part of 'journey_screen.dart';

class _PlanTools extends StatelessWidget {
  const _PlanTools({required this.plan, required this.now});
  final KhatmaPlan plan;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final parts = plan.portions(now);
    return Card(
      child: Column(
        children: [
          if (parts.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 16,
                runSpacing: 8,
                children: [
                  for (final (i, slot) in PrayerSlot.prayers.indexed)
                    if (parts[i] > 0)
                      Text('${slot.label(l)} · ${l.digits(parts[i])}'),
                ],
              ),
            ),
          ListTile(
            leading: const Icon(Icons.tune),
            title: Text(l.planOptions),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              showDragHandle: true,
              builder: (_) => _PlanSettings(plan: plan),
            ),
          ),
          ExpansionTile(
            leading: const Icon(Icons.grid_view_outlined),
            title: Text(l.planMap),
            children: [_PlanMap(plan: plan)],
          ),
        ],
      ),
    );
  }
}

class _PlanSettings extends StatefulWidget {
  const _PlanSettings({required this.plan});
  final KhatmaPlan plan;
  @override
  State<_PlanSettings> createState() => _PlanSettingsState();
}

class _PlanSettingsState extends State<_PlanSettings> {
  late bool catchUp = widget.plan.catchUp;
  late bool split = widget.plan.weights.length == 5;
  late bool alerts = widget.plan.prayerAlerts;
  late final weights = split
      ? List<int>.of(widget.plan.weights)
      : List.filled(5, 1);
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final store = UserDataStore.instance;
    final preview = store.journey
        .configure(
          catchUp: catchUp,
          weights: split ? weights : [],
          alerts: alerts,
        )
        .plan;
    if (preview == null) return const SizedBox.shrink();
    final now = DateTime.now();
    final parts = preview.portions(now);
    final hasCity = PrayerPreferences.read() != null;
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
        children: [
          Text(
            l.planOptions,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          Text(
            l.portionReminderTitle(preview.target(now)),
            textAlign: TextAlign.center,
          ),
          SwitchListTile(
            title: Text(l.planCatchUp),
            subtitle: Text(catchUp ? l.planDate : l.planExtend),
            value: catchUp,
            onChanged: (v) => setState(() => catchUp = v),
          ),
          SwitchListTile(
            title: Text(l.planSplit),
            value: split,
            onChanged: (v) => setState(() => split = v),
          ),
          if (split) ...[
            Text(l.planWeights, textAlign: TextAlign.center),
            for (final (i, slot) in PrayerSlot.prayers.indexed)
              Row(
                children: [
                  Expanded(child: Text(slot.label(l))),
                  IconButton(
                    tooltip: '−',
                    onPressed: weights[i] > 0
                        ? () => setState(() => weights[i]--)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text(l.digits(weights[i])),
                  IconButton(
                    tooltip: '+',
                    onPressed: weights[i] < 99
                        ? () => setState(() => weights[i]++)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                  Expanded(
                    child: Text(
                      l.pageAbbr(parts.isEmpty ? 0 : parts[i]),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            if (LocalReminderService.supportsPrayerNotifications)
              SwitchListTile(
                title: Text(l.planAlerts),
                subtitle: hasCity ? null : Text(l.planCity),
                value: alerts && hasCity,
                onChanged: hasCity ? (v) => setState(() => alerts = v) : null,
              ),
          ],
          FilledButton(
            onPressed: split && parts.isEmpty
                ? null
                : () async {
                    final notify = split && alerts && hasCity;
                    if (notify &&
                        !await LocalReminderService.instance
                            .requestPermissions()) {
                      if (context.mounted) {
                        await showDialog<void>(
                          context: context,
                          builder: (c) => AlertDialog(
                            content: Text(l.prayerNotificationsPermission),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(c),
                                child: Text(l.close),
                              ),
                            ],
                          ),
                        );
                      }
                      return;
                    }
                    await store.configureKhatma(
                      catchUp: catchUp,
                      weights: split ? weights : [],
                      alerts: notify,
                    );
                    if (context.mounted) Navigator.pop(context);
                  },
            child: Text(l.save),
          ),
        ],
      ),
    );
  }
}

class _PlanMap extends StatelessWidget {
  const _PlanMap({required this.plan});
  final KhatmaPlan plan;
  @override
  Widget build(BuildContext context) {
    final repo = QuranRepository.instance;
    final l = context.l10n;
    final groups = <int, List<int>>{};
    for (var p = 1; p <= mushafPageCount; p++) {
      groups.putIfAbsent(repo.getPage(p).juzNumber, () => []).add(p);
    }
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Text('${l.planFirstGap} · ${l.digits(plan.currentPage)}'),
          const SizedBox(height: 8),
          GridView.extent(
            maxCrossAxisExtent: 82,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
            children: [
              for (final group in groups.entries)
                Builder(
                  builder: (c) {
                    final pages = group.value
                        .where((p) => p >= plan.startPage)
                        .toList();
                    final missing = pages
                        .where((p) => !plan.hasRead(p))
                        .toList();
                    final done = pages.length - missing.length;
                    final state = pages.isEmpty
                        ? l.planMissing
                        : missing.isEmpty
                        ? l.planComplete
                        : done > 0
                        ? l.planPartial
                        : l.planNew;
                    final colors = Theme.of(context).colorScheme;
                    final color = pages.isEmpty
                        ? colors.surface
                        : missing.isEmpty
                        ? Colors.green.withValues(alpha: 0.25)
                        : done > 0
                        ? Colors.amber.withValues(alpha: 0.28)
                        : colors.surfaceContainerHighest;
                    return Material(
                      color: color,
                      borderRadius: BorderRadius.circular(12),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (d) => AlertDialog(
                            title: Text('${l.juzNumber(group.key)} · $state'),
                            content: SingleChildScrollView(
                              child: Text(
                                missing.isEmpty
                                    ? state
                                    : '${l.planUnread}\n${missing.map((p) => l.digits(p)).join(' · ')}',
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(d),
                                child: Text(l.close),
                              ),
                            ],
                          ),
                        ),
                        child: Semantics(
                          label: '${l.juzNumber(group.key)} $state',
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  l.digits(group.key),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                                Text(
                                  pages.isEmpty
                                      ? '—'
                                      : '${l.digits(done)}/${l.digits(pages.length)}',
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _History extends StatelessWidget {
  const _History({required this.journey});
  final ReadingJourney journey;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Card(
      child: ExpansionTile(
        title: Text(l.planHistory),
        leading: const Icon(Icons.history),
        subtitle: Text(l.completedKhatmas(journey.completedKhatmas)),
        children: [
          for (final row in journey.history)
            Builder(
              builder: (c) {
                final days = row['days'] as int? ?? 0;
                final seconds = row['seconds'] as int? ?? 0;
                final time = [
                  seconds ~/ 3600,
                  seconds ~/ 60 % 60,
                  seconds % 60,
                ].map((v) => v.toString().padLeft(2, '0')).join(':');
                return ListTile(
                  title: Text(
                    l.digits("${row['start']} – ${row['end']}"),
                    textDirection: TextDirection.ltr,
                  ),
                  subtitle: Text(
                    '${l.daysCount(days)} · ${l.planTime} ${l.digits(time)}\n${l.planAverage} · ${days == 0 ? '—' : l.digits(((row['pages'] as int) / days).toStringAsFixed(1))}',
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
