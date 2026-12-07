import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/core/models/routeStep.dart';

class NavigationStepsSheet extends StatelessWidget {
  final List<RouteStep> routeSteps;
  final int currentStepIndex;
  final VoidCallback onClose;
  final void Function(int index, RouteStep step) onSelectStep;

  const NavigationStepsSheet({
    super.key,
    required this.routeSteps,
    required this.currentStepIndex,
    required this.onClose,
    required this.onSelectStep,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Turn-by-Turn Guidance',
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      '${routeSteps.length} street maneuvers • Kathmandu Network',
                      style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF64748B)),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
                  onPressed: onClose,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          Expanded(
            child: routeSteps.isEmpty
                ? Center(
                    child: Text(
                      'No turn steps available for this route',
                      style: GoogleFonts.outfit(color: const Color(0xFF94A3B8)),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: routeSteps.length,
                    separatorBuilder: (context, index) => const Divider(height: 16, color: Color(0xFFF1F5F9)),
                    itemBuilder: (ctx, idx) {
                      final step = routeSteps[idx];
                      final isPassed = idx < currentStepIndex;
                      final isCurrent = idx == currentStepIndex;

                      return InkWell(
                        onTap: () => onSelectStep(idx, step),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: isCurrent ? const Color(0xFFDCFCE7) : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: isCurrent
                                      ? const Color(0xFF16A34A)
                                      : (isPassed ? const Color(0xFFCBD5E1) : const Color(0xFFF1F5F9)),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  step.icon,
                                  size: 20,
                                  color: isCurrent ? Colors.white : const Color(0xFF334155),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      step.instruction,
                                      style: GoogleFonts.outfit(
                                        fontSize: 13.5,
                                        fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                                        color: isCurrent
                                            ? const Color(0xFF15803D)
                                            : const Color(0xFF0F172A),
                                      ),
                                    ),
                                    Text(
                                      step.streetName,
                                      style: GoogleFonts.outfit(
                                        fontSize: 11.5,
                                        color: const Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                step.formattedDistance,
                                style: GoogleFonts.outfit(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF475569),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
