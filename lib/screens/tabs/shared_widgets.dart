import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/models/attendance_record.dart';
import 'package:kottra_app/screens/tabs/tab_colors.dart';
import 'package:kottra_app/screens/tabs/tab_helpers.dart';

// ── Avatar ────────────────────────────────────────────────────────────────────

class TabAvatar extends StatelessWidget {
  const TabAvatar({
    super.key,
    required this.initials,
    this.size = 44,
    this.imageUrl,
    this.imageBytes,
    this.useGradient = false,
  });

  final String initials;
  final double size;
  final String? imageUrl;

  /// Inline image bytes (e.g. a base64 photo decoded from a `users/{uid}` doc).
  /// Takes precedence over [imageUrl] when both are provided.
  final Uint8List? imageBytes;
  final bool useGradient;

  @override
  Widget build(BuildContext context) {
    final bytes = imageBytes;
    if (bytes != null && bytes.isNotEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(shape: BoxShape.circle),
        clipBehavior: Clip.antiAlias,
        child: Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _initialsWidget(context),
        ),
      );
    }
    if (imageUrl != null) {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(shape: BoxShape.circle),
        clipBehavior: Clip.antiAlias,
        child: Image.network(
          imageUrl!,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _initialsWidget(context),
        ),
      );
    }
    return _initialsWidget(context);
  }

  Widget _initialsWidget(BuildContext context) {
    final c = appColors(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: useGradient
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [c.primary, c.primaryDark],
              )
            : null,
        color: useGradient ? null : Colors.white.withValues(alpha: 0.2),
        border: useGradient
            ? null
            : Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

// ── Section Header ────────────────────────────────────────────────────────────

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    return Text(
      title,
      style: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w800,
        color: c.textPrimary,
      ),
    );
  }
}

// ── Attendance List Item ──────────────────────────────────────────────────────

class AttendanceListItem extends StatelessWidget {
  const AttendanceListItem({super.key, required this.record});

  final AttendanceRecord record;

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    final l10n = AppLocalizations.of(context)!;
    final cfg = _statusConfig(record.status, c, l10n);
    final displayDate = record.checkIn ?? record.checkOut ?? record.date.toDate();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: c.shadowSubtle,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: cfg.background,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              '${displayDate.day}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: cfg.color,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (record.checkIn != null)
                  Text(
                    '${l10n.photoIn}: ${fmtDateShort(record.checkIn!)} ${fmtTime(record.checkIn)}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                if (record.checkOut != null) ...[
                  if (record.checkIn != null) const SizedBox(height: 4),
                  Text(
                    '${l10n.photoOut}: ${fmtDateShort(record.checkOut!)} ${fmtTime(record.checkOut)}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                ],
                if (record.checkIn == null && record.checkOut == null) ...[
                  Text(
                    fmtDateShort(record.date.toDate()),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    record.status == AttendanceStatus.absent
                        ? l10n.noAttendanceRecorded
                        : record.status == AttendanceStatus.leave
                            ? record.leaveNote ?? l10n.onLeave
                            : record.status == AttendanceStatus.holiday
                                ? l10n.publicHoliday
                                : record.status == AttendanceStatus.dayOff
                                    ? l10n.scheduledDayOff
                                    : '--:--',
                    style: TextStyle(
                      fontSize: 12,
                      color: c.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                if (record.checkInPhotoUrl != null ||
                    record.checkOutPhotoUrl != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (record.checkInPhotoUrl != null)
                        AttendancePhotoThumb(
                          url: record.checkInPhotoUrl!,
                          label: l10n.photoIn,
                        ),
                      if (record.checkInPhotoUrl != null &&
                          record.checkOutPhotoUrl != null)
                        const SizedBox(width: 8),
                      if (record.checkOutPhotoUrl != null)
                        AttendancePhotoThumb(
                          url: record.checkOutPhotoUrl!,
                          label: l10n.photoOut,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: cfg.background,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  cfg.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: cfg.color,
                  ),
                ),
              ),
              if (record.duration != null) ...[
                const SizedBox(height: 4),
                Text(
                  fmtDuration(record.duration!, l10n),
                  style: TextStyle(
                    fontSize: 11,
                    color: c.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  StatusConfig _statusConfig(
    AttendanceStatus status,
    AppColors c,
    AppLocalizations l10n,
  ) {
    return switch (status) {
      AttendanceStatus.present => StatusConfig(
          label: l10n.present,
          color: c.success,
          background: c.successLight,
        ),
      AttendanceStatus.late => StatusConfig(
          label: l10n.late,
          color: c.warning,
          background: c.warningLight,
        ),
      AttendanceStatus.absent => StatusConfig(
          label: l10n.absent,
          color: c.error,
          background: c.errorLight,
        ),
      AttendanceStatus.leave => StatusConfig(
          label: l10n.leave,
          color: c.primary,
          background: c.infoLight,
        ),
      AttendanceStatus.holiday => StatusConfig(
          label: l10n.holiday,
          color: c.holiday,
          background: c.holidayLight,
        ),
      AttendanceStatus.dayOff => StatusConfig(
          label: l10n.dayOff,
          color: c.primary,
          background: c.infoLight,
        ),
    };
  }
}

class StatusConfig {
  const StatusConfig({
    required this.label,
    required this.color,
    required this.background,
  });

  final String label;
  final Color color;
  final Color background;
}

// ── Attendance Photo Thumbnail ────────────────────────────────────────────────

/// A small rounded thumbnail of a check-in/out photo. The [label] chip marks it
/// as the "In" or "Out" photo; tapping opens a zoomable full-screen viewer.
class AttendancePhotoThumb extends StatelessWidget {
  const AttendancePhotoThumb({
    super.key,
    required this.url,
    required this.label,
  });

  final String url;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    final resolved = resolveStorageUrl(url)!;

    return GestureDetector(
      onTap: () => _openViewer(context, resolved),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 44,
              height: 44,
              color: c.infoLight,
              child: Image.network(
                resolved,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : Center(
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: c.primary,
                          ),
                        ),
                      ),
                errorBuilder: (_, _, _) => Icon(
                  Icons.broken_image_outlined,
                  size: 20,
                  color: c.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: c.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _openViewer(BuildContext context, String resolvedUrl) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) => GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                child: Image.network(
                  resolvedUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.broken_image_outlined,
                    size: 48,
                    color: Colors.white54,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 16,
              child: IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
