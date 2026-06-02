import 'package:flutter/material.dart';
import 'package:bishkek_air/l10n/app_localizations.dart';
import 'package:bishkek_air/theme/app_theme_extension.dart';

class EducationScreen extends StatelessWidget {
  const EducationScreen({super.key});

  List<_Topic> _topics(AppLocalizations l10n) => [
        _Topic(
          title: l10n.topicSmogTitle,
          subtitle: l10n.topicSmogSubtitle,
          icon: Icons.cloud,
          body: l10n.topicSmogBody,
        ),
        _Topic(
          title: l10n.topicInversionTitle,
          subtitle: l10n.topicInversionSubtitle,
          icon: Icons.thermostat_outlined,
          body: l10n.topicInversionBody,
        ),
        _Topic(
          title: l10n.topicWhoTitle,
          subtitle: l10n.topicWhoSubtitle,
          icon: Icons.medical_services_outlined,
          body: l10n.topicWhoBody,
        ),
        _Topic(
          title: l10n.topicAqiTitle,
          subtitle: l10n.topicAqiSubtitle,
          icon: Icons.speed_outlined,
          body: l10n.topicAqiBody,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final topics = _topics(l10n);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
          children: [
            _HandbookHeader(l10n: l10n),
            const SizedBox(height: 28),
            for (var i = 0; i < topics.length; i++) ...[
              _HandbookTopicCard(topic: topics[i]),
              if (i < topics.length - 1) const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _HandbookHeader extends StatelessWidget {
  const _HandbookHeader({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: theme.primary.withOpacity(0.35),
                blurRadius: 28,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.primary.withOpacity(0.25),
                  theme.secondary.withOpacity(0.12),
                ],
              ),
              border: Border.all(color: theme.primary.withOpacity(0.35)),
            ),
            child: Icon(
              Icons.info_outline_rounded,
              color: theme.primary,
              size: 28,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.handbookTitle,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: theme.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 26,
              ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            l10n.handbookSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: 15,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }
}

class _HandbookTopicCard extends StatefulWidget {
  const _HandbookTopicCard({required this.topic});

  final _Topic topic;

  @override
  State<_HandbookTopicCard> createState() => _HandbookTopicCardState();
}

class _HandbookTopicCardState extends State<_HandbookTopicCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final topic = widget.topic;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: theme.cardSurfaceAlt.withOpacity(theme.isDark ? 0.92 : 0.98),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.glassBorder),
            boxShadow: theme.isDark
                ? null
                : [
                    BoxShadow(
                      color: theme.shadowColor,
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _TopicIcon(icon: topic.icon),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            topic.title,
                            style: TextStyle(
                              color: theme.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            topic.subtitle,
                            style: TextStyle(
                              color: theme.textTertiary,
                              fontSize: 13,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: theme.textTertiary.withOpacity(0.9),
                        size: 26,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox.shrink(),
                secondChild: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Text(
                    topic.body,
                    style: TextStyle(
                      color: theme.textSecondary,
                      fontSize: 14,
                      height: 1.55,
                    ),
                  ),
                ),
                crossFadeState: _expanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 220),
                sizeCurve: Curves.easeOut,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopicIcon extends StatelessWidget {
  const _TopicIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return SizedBox(
      width: 40,
      height: 40,
      child: Icon(icon, size: 28, color: theme.primary),
    );
  }
}

class _Topic {
  const _Topic({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.body,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String body;
}
