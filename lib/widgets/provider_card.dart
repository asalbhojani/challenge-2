import 'package:flutter/material.dart';
import '../models/provider_model.dart';

class ProviderCard extends StatelessWidget {
  final ProviderModel provider;
  final VoidCallback? onTap;

  const ProviderCard({super.key, required this.provider, this.onTap});

  // Category → icon mapping
  static const _categoryIcons = {
    'AC Technician': Icons.ac_unit,
    'Plumber': Icons.plumbing,
    'Electrician': Icons.electrical_services,
    'Home Tutor': Icons.school_outlined,
    'Beautician': Icons.face_retouching_natural,
    'Carpenter': Icons.handyman_outlined,
    'Painter': Icons.format_paint_outlined,
    'Mechanic': Icons.car_repair,
  };

  static const _categoryColors = {
    'AC Technician': Color(0xFF0288D1),
    'Plumber': Color(0xFF0097A7),
    'Electrician': Color(0xFFF57F17),
    'Home Tutor': Color(0xFF7B1FA2),
    'Beautician': Color(0xFFE91E8C),
    'Carpenter': Color(0xFF6D4C41),
    'Painter': Color(0xFF388E3C),
    'Mechanic': Color(0xFF455A64),
  };

  Color get _accentColor =>
      _categoryColors[provider.serviceCategories.first] ??
      const Color(0xFF00796B);

  IconData get _icon =>
      _categoryIcons[provider.serviceCategories.first] ?? Icons.work_outline;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // ── Header band ────────────────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _accentColor,
                    _accentColor.withValues(alpha: 0.75),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  // Avatar
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.2),
                      border: Border.all(color: Colors.white54, width: 2),
                    ),
                    child: Icon(_icon, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 12),
                  // Name + category
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          provider.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            provider.serviceCategories.first,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Availability badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: provider.isAvailable
                          ? Colors.greenAccent.shade700
                          : Colors.white24,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      provider.isAvailable ? 'Available' : 'Busy',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Body ───────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Location + schedule
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined,
                          size: 15, color: Colors.grey.shade500),
                      const SizedBox(width: 4),
                      Text(
                        '${provider.location}, ${provider.city}',
                        style: TextStyle(
                            color: Colors.grey.shade600, fontSize: 13),
                      ),
                      const Spacer(),
                      Icon(Icons.access_time,
                          size: 14, color: Colors.grey.shade500),
                      const SizedBox(width: 4),
                      Text(
                        provider.availabilitySchedule,
                        style: TextStyle(
                            color: Colors.grey.shade600, fontSize: 12),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // ── Stat row ─────────────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _StatTile(
                        icon: Icons.star_rounded,
                        iconColor: Colors.amber,
                        label: 'Rating',
                        value: provider.rating.toStringAsFixed(1),
                        sub: '(${provider.reviewCount})',
                      ),
                      _StatTile(
                        icon: Icons.check_circle_outline,
                        iconColor: Colors.green,
                        label: 'On Time',
                        value:
                            '${(provider.onTimeScore * 100).toInt()}%',
                      ),
                      _StatTile(
                        icon: Icons.work_history_outlined,
                        iconColor: _accentColor,
                        label: 'Jobs',
                        value:
                            provider.totalJobsCompleted.toString(),
                      ),
                      _StatTile(
                        icon: Icons.currency_rupee,
                        iconColor: Colors.teal,
                        label: 'Per Hour',
                        value:
                            'PKR ${provider.hourlyRate.toInt()}',
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // ── Risk + specialization bar ─────────────────────────
                  Row(
                    children: [
                      _SpecBadge(
                          label: provider.specializationLevel,
                          color: _accentColor),
                      const SizedBox(width: 8),
                      _RiskPill(riskScore: provider.riskScore),
                      const Spacer(),
                      // Book button
                      ElevatedButton(
                        onPressed: provider.isAvailable ? onTap : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _accentColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 8),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: const Text('Book Now',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Small helper widgets ───────────────────────────────────────────────────────

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String? sub;

  const _StatTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 18),
        const SizedBox(height: 2),
        Row(
          children: [
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 12)),
            if (sub != null)
              Text(sub!,
                  style: TextStyle(
                      fontSize: 10, color: Colors.grey.shade500)),
          ],
        ),
        Text(label,
            style:
                TextStyle(fontSize: 10, color: Colors.grey.shade500)),
      ],
    );
  }
}

class _SpecBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _SpecBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}

class _RiskPill extends StatelessWidget {
  final double riskScore;

  const _RiskPill({required this.riskScore});

  Color get _color {
    if (riskScore <= 0.08) return Colors.green;
    if (riskScore <= 0.18) return Colors.orange;
    return Colors.red;
  }

  String get _label {
    if (riskScore <= 0.08) return 'Low Risk';
    if (riskScore <= 0.18) return 'Med Risk';
    return 'High Risk';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.shield_outlined, size: 12, color: _color),
          const SizedBox(width: 3),
          Text(_label,
              style: TextStyle(
                  color: _color,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
