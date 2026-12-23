import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/hr_employee.dart';
import '../../../view_models/attendance_view_model.dart';
import '../../scan/attendance_qr.dart';
import '../../scan/scan_screen.dart';
import '../tab_colors.dart';
import '../tab_helpers.dart';

class CheckInCard extends StatelessWidget {
  const CheckInCard({super.key, required this.attendanceViewModel});

  final AttendanceViewModel attendanceViewModel;

  String _formatCheckInError(Object error, AppLocalizations localizations) {
    if (error is LocationRequiredException) {
      return localizations.locationRequiredRemote;
    }
    if (error is CheckInWindowClosedException) {
      return _checkInWindowMessage(
          error.availability, error.time, localizations)!;
    }
    if (error is FirebaseFunctionsException) {
      return error.message ?? 'Check-in failed.';
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  /// Why check-in is unavailable under the store's check-in window, or null
  /// while it is open.
  String? _checkInWindowMessage(CheckInAvailability availability,
      DateTime? time, AppLocalizations localizations) {
    return switch (availability) {
      CheckInAvailability.open => null,
      CheckInAvailability.notYetOpen =>
        localizations.checkInWindowOpensAt(fmtTime(time)),
      CheckInAvailability.shiftEnded =>
        localizations.checkInWindowShiftEnded(fmtTime(time)),
    };
  }

  Future<String?> _promptForNote(BuildContext context, String action) async {
    final c = appColors(context);
    final textController = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(action, style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(action == AppLocalizations.of(context)!.checkIn ? AppLocalizations.of(context)!.addNoteCheckInLate : AppLocalizations.of(context)!.addNoteCheckOutEarly, style: TextStyle(color: c.textSecondary, fontSize: 14)),
              const SizedBox(height: 16),
              TextField(
                controller: textController,
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context)!.noteRequired,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: c.surface,
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(), // returns null, meaning cancel
              child: Text(AppLocalizations.of(context)!.cancel, style: TextStyle(color: c.textSecondary)),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: textController,
              builder: (context, value, child) {
                final isEnabled = value.text.trim().isNotEmpty;
                return ElevatedButton(
                  onPressed: isEnabled ? () => Navigator.of(context).pop(value.text.trim()) : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text(AppLocalizations.of(context)!.confirm),
                );
              },
            ),
          ],
        );
      },
    );
  }


  /// When the store requires a photo on attendance, opens the camera and
  /// returns the captured bytes. `proceed` is false when the employee cancelled
  /// or the capture failed (the caller should abort); when a photo isn't
  /// required, returns `proceed: true` with null bytes.
  Future<({bool proceed, Uint8List? bytes})> _captureIfRequired(
      BuildContext context) async {
    if (!attendanceViewModel.requiresAttendancePhoto) {
      return (proceed: true, bytes: null);
    }
    try {
      final bytes = await attendanceViewModel.capturePhoto();
      if (bytes == null) return (proceed: false, bytes: null); // cancelled
      return (proceed: true, bytes: bytes);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.photoCaptureFailed)),
        );
      }
      return (proceed: false, bytes: null);
    }
  }

  /// When the store uses QR attendance, opens the scanner and returns the
  /// scanned store payload to forward as `qrToken`. Returns null if the user
  /// backed out of the scanner (caller should abort). For button-mode stores it
  /// returns an empty string, meaning "proceed with no token".
  Future<String?> _scanIfRequired(BuildContext context, String title) async {
    if (!attendanceViewModel.usesQrAttendance) return '';
    final storeId = attendanceViewModel.storeId;
    if (storeId == null) return null;
    final l = AppLocalizations.of(context)!;
    return Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => ScanScreen(
          title: title,
          instruction: l.scanQrInstruction,
          validate: (raw) => switch (validateAttendanceQr(raw, storeId)) {
            AttendanceQrResult.valid => null,
            AttendanceQrResult.wrongStore => l.qrWrongStore,
            AttendanceQrResult.invalid => l.qrInvalidCode,
          },
        ),
      ),
    );
  }

  Future<void> _handleCheckIn(BuildContext context) async {
    final qrToken = await _scanIfRequired(
      context, AppLocalizations.of(context)!.scanToCheckIn);
    if (qrToken == null) return; // Scanner cancelled
    if (!context.mounted) return;

    String? note;
    if (attendanceViewModel.isLateCheckIn) {
      note = await _promptForNote(context, AppLocalizations.of(context)!.checkIn);
      if (note == null) return; // User cancelled
      if (!context.mounted) return;
    }

    final photo = await _captureIfRequired(context);
    if (!photo.proceed) return; // Photo required but cancelled/failed
    if (!context.mounted) return;

    final localizations = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final result = await attendanceViewModel.checkIn(
        lateCheckInNote: note?.isEmpty ?? true ? null : note,
        qrToken: qrToken.isEmpty ? null : qrToken,
        photoBytes: photo.bytes,
      );
      if (result == null) return;
      final String message;
      if (result.queuedOffline) {
        message = localizations.checkInQueuedOffline;
        HapticFeedback.lightImpact();
      } else if (result.alreadyCheckedIn) {
        message = localizations.alreadyCheckedIn;
      } else if (result.success) {
        message = localizations.checkInSuccess(result.status.value);
        HapticFeedback.mediumImpact();
      } else {
        message = localizations.checkInFailed;
        HapticFeedback.heavyImpact();
      }
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } catch (error) {
      HapticFeedback.heavyImpact();
      messenger.showSnackBar(
        SnackBar(content: Text(_formatCheckInError(error, localizations))),
      );
    }
  }

  Future<void> _handleCheckOut(BuildContext context) async {
    final qrToken = await _scanIfRequired(
      context, AppLocalizations.of(context)!.scanToCheckOut);
    if (qrToken == null) return; // Scanner cancelled
    if (!context.mounted) return;

    String? note;
    if (attendanceViewModel.isEarlyCheckOut) {
      note = await _promptForNote(context, AppLocalizations.of(context)!.checkOut);
      if (note == null) return; // User cancelled
      if (!context.mounted) return;
    }

    final photo = await _captureIfRequired(context);
    if (!photo.proceed) return; // Photo required but cancelled/failed
    if (!context.mounted) return;

    final localizations = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final result = await attendanceViewModel.checkOut(
        earlyCheckOutNote: note?.isEmpty ?? true ? null : note,
        qrToken: qrToken.isEmpty ? null : qrToken,
        photoBytes: photo.bytes,
      );
      if (result == null) return;
      final String message;
      if (result.queuedOffline) {
        message = localizations.checkOutQueuedOffline;
        HapticFeedback.lightImpact();
      } else if (result.alreadyCheckedOut) {
        message = localizations.alreadyCheckedOut;
      } else if (result.success) {
        message = localizations.checkOutSuccess;
        HapticFeedback.mediumImpact();
      } else {
        message = localizations.checkOutFailed;
        HapticFeedback.heavyImpact();
      }
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } catch (error) {
      HapticFeedback.heavyImpact();
      messenger.showSnackBar(
        SnackBar(content: Text(_formatCheckInError(error, localizations))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    final usesQr = attendanceViewModel.usesQrAttendance;
    final isCheckedIn = attendanceViewModel.isCheckedIn;
    final checkInTime = attendanceViewModel.checkInTime;
    final checkOutTime = attendanceViewModel.checkOutTime;
    final isCheckedOut = !isCheckedIn && checkOutTime != null;

    Duration? elapsed;
    if (isCheckedIn && checkInTime != null) {
      elapsed = DateTime.now().difference(checkInTime);
    } else if (!isCheckedIn && checkInTime != null && checkOutTime != null) {
      elapsed = checkOutTime.difference(checkInTime);
    }

    final isOnLeave = attendanceViewModel.isOnLeave;
    final isAbsent = attendanceViewModel.isAbsent;
    final isDayOff = attendanceViewModel.isDayOff;
    final isBlocked = isOnLeave || isAbsent || isDayOff;
    final localizations = AppLocalizations.of(context)!;
    final blockedLabel = isOnLeave
        ? localizations.onLeave
        : isDayOff
            ? localizations.dayOff
            : localizations.absent;
    // Outside the store's check-in window: disable check-in and say why.
    final windowMessage = (isCheckedIn || isCheckedOut)
        ? null
        : _checkInWindowMessage(attendanceViewModel.checkInAvailability,
            attendanceViewModel.checkInWindowTime, localizations);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: c.shadow,
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // The badges wrap when they don't fit beside the running time.
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isBlocked
                            ? c.warningLight
                            : (isCheckedIn ? c.successLight : c.infoLight),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isBlocked
                                  ? c.warning
                                  : (isCheckedIn ? c.success : c.textSecondary),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isBlocked
                                ? blockedLabel
                                : (isCheckedIn
                                    ? AppLocalizations.of(context)!.checkedIn
                                    : (isCheckedOut
                                        ? AppLocalizations.of(context)!.checkedOut
                                        : AppLocalizations.of(context)!.notCheckedIn)),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isBlocked
                                  ? c.warning
                                  : (isCheckedIn ? c.success : c.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (attendanceViewModel.hasPendingSync) ...[
                      // Tap to force a sync attempt now, in case the automatic retry
                      // hasn't fired yet.
                      InkWell(
                        onTap: attendanceViewModel.isSyncing
                            ? null
                            : () => attendanceViewModel.retrySync(),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: c.warningLight,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 10,
                                height: 10,
                                child: attendanceViewModel.isSyncing
                                    ? CircularProgressIndicator(
                                        strokeWidth: 2, color: c.warning)
                                    : Icon(Icons.cloud_upload_outlined,
                                        size: 10, color: c.warning),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                localizations.pendingSync,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: c.warning,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (elapsed != null) ...[
                const SizedBox(width: 8),
                Text(
                  fmtDuration(elapsed, localizations),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _TimeDisplay(
                  label: AppLocalizations.of(context)!.checkIn,
                  time: fmtTime(checkInTime),
                  iconColor: c.success,
                  icon: Icons.login_rounded,
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: c.divider,
                margin: const EdgeInsets.symmetric(horizontal: 16),
              ),
              Expanded(
                child: _TimeDisplay(
                  label: AppLocalizations.of(context)!.checkOut,
                  time: fmtTime(checkOutTime),
                  iconColor: c.error,
                  icon: Icons.logout_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (isBlocked)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.infoLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                isOnLeave
                    ? '${AppLocalizations.of(context)!.onLeaveToday}${attendanceViewModel.todayRecord?.leaveType != null ? ' (${attendanceViewModel.todayRecord!.leaveType!.value})' : ''}.'
                    : isDayOff
                        ? AppLocalizations.of(context)!.onDayOffToday
                        : AppLocalizations.of(context)!.absent,
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: isCheckedOut
                      ? null
                      : LinearGradient(
                          colors: isCheckedIn
                              ? [c.error, const Color(0xFFC0392B)]
                              : [c.primary, c.primaryDark],
                        ),
                  color: isCheckedOut ? c.divider : null,
                  boxShadow: [
                    if (!isCheckedOut)
                      BoxShadow(
                        color: (isCheckedIn ? c.error : c.primary)
                            .withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: (attendanceViewModel.isActionLoading ||
                          isCheckedOut ||
                          windowMessage != null ||
                          (isCheckedIn && attendanceViewModel.isCheckOutLocked))
                      ? null
                      : isCheckedIn
                      ? () => _handleCheckOut(context)
                      : () => _handleCheckIn(context),
                  icon: attendanceViewModel.isActionLoading
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                      : Icon(
                    isCheckedOut
                        ? Icons.check_circle_rounded
                        : (usesQr
                            ? Icons.qr_code_scanner_rounded
                            : (isCheckedIn ? Icons.logout_rounded : Icons.login_rounded)),
                    size: 20,
                  ),
                  label: Text(isCheckedOut
                      ? AppLocalizations.of(context)!.checkedOut
                      : (isCheckedIn
                          ? (usesQr
                              ? AppLocalizations.of(context)!.scanToCheckOut
                              : AppLocalizations.of(context)!.checkOut)
                          : (usesQr
                              ? AppLocalizations.of(context)!.scanToCheckIn
                              : AppLocalizations.of(context)!.checkIn))),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: isCheckedOut ? c.textSecondary : Colors.white,
                    disabledForegroundColor: isCheckedOut ? c.textSecondary : null,
                    shadowColor: Colors.transparent,
                    minimumSize: const Size.fromHeight(52),
                    shape: const StadiumBorder(),
                    textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          if (!isBlocked && windowMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                windowMessage,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textSecondary, fontSize: 13),
              ),
            ),
          if (isCheckedIn && attendanceViewModel.isCheckOutLocked)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                localizations.checkOutAvailableAfterMinShift,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textSecondary, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimeDisplay extends StatelessWidget {
  const _TimeDisplay({
    required this.label,
    required this.time,
    required this.iconColor,
    required this.icon,
  });

  final String label;
  final String time;
  final Color iconColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(height: 6),
        Text(
          time,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: c.textPrimary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: c.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}