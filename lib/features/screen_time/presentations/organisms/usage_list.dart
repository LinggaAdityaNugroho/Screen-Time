import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:installed_apps/installed_apps.dart';
import 'package:installed_apps/app_info.dart';
import '../providers/usage_provider.dart';

class UsageList extends ConsumerWidget {
  const UsageList({super.key});

  String _formatDuration(Duration d) {
    if (d.inHours > 0) {
      return "${d.inHours}h ${d.inMinutes % 60}m";
    }
    return "${d.inMinutes}m";
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usageAsync = ref.watch(usageListProvider);

    return usageAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text("Error: $e", style: const TextStyle(color: Colors.white70)),
      ),
      data: (apps) {
        if (apps.isEmpty) return const SizedBox();

        final int totalUsage = apps.fold(
          0,
          (sum, item) => sum + item.usage.inMinutes,
        );

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: apps.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final app = apps[index];
            final double progress = totalUsage > 0
                ? (app.usage.inMinutes / totalUsage)
                : 0.0;

            return FutureBuilder<AppInfo?>(
              future: InstalledApps.getAppInfo(app.packageName),
              builder: (context, snapshot) {
                // Ambil nama asli dari sistem, jika gagal baru pakai appName bawaan app_usage
                final String realName = snapshot.data?.name ?? app.appName;

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E212A),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      // --- ICON DENGAN FADE-IN ---
                      Container(
                        width: 45,
                        height: 45,
                        decoration: const BoxDecoration(
                          color: Color(0xFF111319),
                          shape: BoxShape.circle,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(25),
                          child: snapshot.data?.icon != null
                              ? Image.memory(
                                  snapshot.data!.icon!,
                                  fit: BoxFit.cover,
                                  frameBuilder:
                                      (context, child, frame, wasSync) {
                                        if (wasSync) return child;
                                        return AnimatedOpacity(
                                          opacity: frame == null ? 0 : 1,
                                          duration: const Duration(
                                            milliseconds: 500,
                                          ),
                                          child: child,
                                        );
                                      },
                                  errorBuilder: (c, e, s) => const Icon(
                                    Icons.apps,
                                    color: Color(0xFF818CF8),
                                  ),
                                )
                              : const Icon(
                                  Icons.apps,
                                  color: Color(0xFF818CF8),
                                ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // --- INFO NAMA & PROGRESS ---
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              realName, // 🔥 Nama asli aplikasi
                              style: const TextStyle(
                                color: Color(0xFFE2E8F0),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 3,
                                backgroundColor: Colors.white10,
                                color: const Color(0xFF818CF8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),

                      // --- DURASI DI KANAN ---
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _formatDuration(app.usage),
                            style: const TextStyle(
                              color: Color(0xFFE2E8F0),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Icon(
                            Icons.timer_outlined,
                            color: Color(0xFF94A3B8),
                            size: 18,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
