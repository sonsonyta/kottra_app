import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

abstract class QrImageServiceBase {
  /// Lets the user choose a photo and returns the text of every QR code in it,
  /// or null if they chose nothing.
  Future<List<String>?> pickAndRead();
}

class QrImageService implements QrImageServiceBase {
  @override
  Future<List<String>?> pickAndRead() async {
    final XFile? image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      // Avoids asking for access to the whole photo library on iOS.
      requestFullMetadata: false,
    );
    if (image == null) {
      return null;
    }

    // Not through a MobileScannerController: disposing one can stop the camera
    // of the scan screen this is used from.
    final BarcodeCapture? capture = await MobileScannerPlatform.instance
        .analyzeImage(image.path, formats: const [BarcodeFormat.qrCode]);
    return [
      for (final Barcode code in capture?.barcodes ?? const <Barcode>[])
        ?code.rawValue,
    ];
  }
}
