import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/summary_provider.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<SummaryProvider>(
      builder: (context, provider, _) {
        final summaries = provider.allSummaries;
        if (summaries.isEmpty) {
          return const Scaffold(body: Center(child: Text("No data yet")));
        }

        return DefaultTabController(
          length: summaries.length,
          child: Scaffold(
            appBar: AppBar(
              title: const Text("Daily Summaries"),
              bottom: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: theme.primaryColor,
                labelStyle: const TextStyle(fontWeight: FontWeight.w700),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w500,
                ),
                tabs: summaries
                    .map(
                      (s) => Tab(
                        text: DateFormat(
                          'dd MMM',
                        ).format(DateTime.parse(s.date)),
                      ),
                    )
                    .toList(),
              ),
            ),
            body: TabBarView(
              children: summaries.map((s) {
                final categories = s.categorySeconds.entries.toList()
                  ..sort(
                    (a, b) => b.value.compareTo(a.value),
                  );

                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var entry in categories)
                        Text(
                          "${entry.key}: ${provider.formatTime(entry.value)}",
                          style: const TextStyle(fontSize: 16),
                        ),
                      if (categories.isEmpty)
                        const Text("No time recorded for this day"),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}
