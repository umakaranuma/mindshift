import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/brand.dart';
import '../../core/theme.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';

/// Manage which installed apps count as "doom-scroll" apps.
class FlaggedAppsScreen extends StatefulWidget {
  const FlaggedAppsScreen({super.key});
  @override
  State<FlaggedAppsScreen> createState() => _FlaggedAppsScreenState();
}

class _FlaggedAppsScreenState extends State<FlaggedAppsScreen> {
  List<({String pkg, String label})> _apps = [];
  bool _loading = true;
  String _q = '';
  late Set<String> _sel;

  @override
  void initState() {
    super.initState();
    final s = context.read<AppState>();
    _sel = {...s.flagged};
    _load();
  }

  Future<void> _load() async {
    final s = context.read<AppState>();
    var apps = await s.native.listApps();
    if (apps.isEmpty) {
      // non-Android preview: fall back to the known brand list
      apps = [
        for (final e in kBrands.entries) (pkg: e.key, label: e.value.name),
      ]..sort((a, b) => a.label.compareTo(b.label));
    }
    // real labels for the list come from the native side already
    if (!mounted) return;
    for (final a in apps) {
      s.meta.request(a.pkg);
    }
    setState(() {
      _apps = apps;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    final q = _q.toLowerCase();
    var list = _apps
        .where((a) => q.isEmpty || a.label.toLowerCase().contains(q))
        .toList();
    // known social apps float to the top, then selected, then the rest A-Z
    int rank(String p) =>
        _sel.contains(p) ? 0 : (kBrands.containsKey(p) ? 1 : 2);
    list.sort((a, b) {
      final r = rank(a.pkg).compareTo(rank(b.pkg));
      return r != 0
          ? r
          : a.label.toLowerCase().compareTo(b.label.toLowerCase());
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Flagged apps',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton(
            onPressed: () => setState(() => _sel = {...kDefaultFlagged}),
            child: const Text('Reset', style: TextStyle(color: C.muted)),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Column(
              children: [
                const Text(
                  'Time in flagged apps feeds your daily scroll limit, brain score, streaks and data-burn estimate.',
                  style: TextStyle(color: C.muted, fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (v) => setState(() => _q = v),
                  decoration: InputDecoration(
                    hintText: 'Search apps',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: C.muted,
                    ),
                    filled: true,
                    fillColor: C.card,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: C.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: C.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: C.mint),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: C.mint))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 110),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final a = list[i];
                      final on = _sel.contains(a.pkg);
                      return ListTile(
                        onTap: () => setState(
                          () => on ? _sel.remove(a.pkg) : _sel.add(a.pkg),
                        ),
                        leading: AppIcon(a.pkg, size: 42),
                        title: Text(
                          a.label,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          categoryOf(a.pkg).label,
                          style: const TextStyle(fontSize: 12, color: C.faint),
                        ),
                        trailing: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: on ? C.coral : Colors.transparent,
                            border: Border.all(
                              color: on ? C.coral : C.faint,
                              width: 2,
                            ),
                          ),
                          child: on
                              ? const Icon(
                                  Icons.flag_rounded,
                                  size: 15,
                                  color: C.bg,
                                )
                              : null,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: PrimaryButton(
            'Save ${_sel.length} flagged apps',
            onTap: () async {
              await s.setFlagged(_sel);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ),
      ),
    );
  }
}
