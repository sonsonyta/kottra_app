import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../l10n/app_localizations.dart';
import '../../services/qr_image_service.dart';

/// Full-screen QR scanner. Opens the camera, and pops with the raw scanned
/// payload (a `String`) once [validate] accepts a code. Rejected codes show
/// their message inline so the user can keep scanning; backing out returns
/// `null`.
///
/// Push it and await the result:
/// ```dart
/// final payload = await Navigator.of(context).push<String>(
///   MaterialPageRoute(builder: (_) => ScanScreen(
///     title: l.scanToCheckIn,
///     instruction: l.scanQrInstruction,
///     validate: (raw) => ...)),
/// );
/// ```
class ScanScreen extends StatefulWidget {
  const ScanScreen({
    super.key,
    required this.title,
    required this.instruction,
    required this.validate,
    this.imageService,
  });

  final String title;

  /// Shown under the scan window while there is no error.
  final String instruction;

  /// Returns null to accept the scanned text, or the message to show.
  final String? Function(String raw) validate;

  /// Offers uploading a photo of the login QR code when set. Leave it out for
  /// attendance: a saved photo would let employees check in from anywhere.
  final QrImageServiceBase? imageService;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );

  /// True once we've accepted a valid code and are popping — stops any further
  /// detections from firing a second pop.
  bool _handled = false;

  /// The inline error to show under the scan window (see [ScanScreen.validate]),
  /// cleared shortly after so the employee can retry.
  String? _error;
  Timer? _errorTimer;

  /// True while the user chooses a photo. The camera keeps running behind the
  /// photo picker, so its detections are ignored.
  bool _uploading = false;

  @override
  void dispose() {
    _errorTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled || _uploading) return;
    if (capture.barcodes.isEmpty) return;
    final raw = (capture.barcodes.first.rawValue ?? '').trim();

    final error = widget.validate(raw);
    if (error != null) {
      _showError(error);
      return;
    }
    _accept(raw);
  }

  void _accept(String raw) {
    _handled = true;
    _controller.stop();
    Navigator.of(context).pop(raw);
  }

  Future<void> _upload(QrImageServiceBase service) async {
    final invalidMessage = AppLocalizations.of(context)!.scanUploadInvalid;
    setState(() => _uploading = true);

    List<String>? codes;
    try {
      codes = await service.pickAndRead();
    } catch (error) {
      // Also an [Error] where images can't be read, as on the iOS Simulator.
      debugPrint('Reading the QR image failed: $error');
      codes = const [];
    }
    if (!mounted) return;
    setState(() => _uploading = false);
    if (codes == null) return; // Nothing chosen.

    for (final code in codes) {
      if (widget.validate(code.trim()) == null) {
        _accept(code.trim());
        return;
      }
    }
    _showError(invalidMessage, const Duration(seconds: 6));
  }

  void _showError(
    String message, [
    Duration duration = const Duration(seconds: 3),
  ]) {
    if (_error == message) return;
    setState(() => _error = message);
    _errorTimer?.cancel();
    _errorTimer = Timer(duration, () => setState(() => _error = null));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final imageService = widget.imageService;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: 'Torch',
            icon: const Icon(Icons.flash_on_rounded),
            onPressed: () => _controller.toggleTorch(),
          ),
          IconButton(
            tooltip: 'Switch camera',
            icon: const Icon(Icons.cameraswitch_rounded),
            onPressed: () => _controller.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder: (context, error) => _CameraError(
              message: error.errorCode == MobileScannerErrorCode.permissionDenied
                  ? l.cameraPermissionRequired
                  : error.errorDetails?.message ?? error.errorCode.name,
            ),
          ),
          _ScannerOverlay(error: _error),
          Positioned(
            left: 24,
            right: 24,
            bottom: 48,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _error ?? widget.instruction,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _error != null
                        ? const Color(0xFFFF6B6B)
                        : Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (imageService != null) ...[
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _uploading ? null : () => _upload(imageService),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      disabledBackgroundColor: Colors.white54,
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                    ),
                    icon: const Icon(Icons.image_outlined, size: 20),
                    label: Text(l.scanUploadQr),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dimmed backdrop with a transparent, rounded scan window in the centre.
class _ScannerOverlay extends StatelessWidget {
  const _ScannerOverlay({required this.error});

  final String? error;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final windowSize = size.width * 0.68;
    final borderColor = error != null ? const Color(0xFFFF6B6B) : Colors.white;

    return IgnorePointer(
      child: Center(
        child: Container(
          width: windowSize,
          height: windowSize,
          decoration: BoxDecoration(
            border: Border.all(color: borderColor, width: 3),
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.no_photography_rounded,
                  color: Colors.white70, size: 48),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
