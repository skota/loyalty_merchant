import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:loyaltytruck/constants.dart';
import 'package:loyaltytruck/utils/qr_code_utils.dart';

typedef MerchantQrScannerViewBuilder =
    Widget Function(
      BuildContext context,
      MobileScannerController controller,
      ValueChanged<String> onCodeDetected,
      Rect scanWindow,
      WidgetBuilder placeholderBuilder,
    );

abstract class MerchantQrScannerPermissionHandler {
  const MerchantQrScannerPermissionHandler();

  Future<PermissionStatus> cameraPermissionStatus();

  Future<PermissionStatus> requestCameraPermission();

  Future<bool> openSettings();
}

class DeviceMerchantQrScannerPermissionHandler
    implements MerchantQrScannerPermissionHandler {
  const DeviceMerchantQrScannerPermissionHandler();

  @override
  Future<PermissionStatus> cameraPermissionStatus() {
    return Permission.camera.status;
  }

  @override
  Future<PermissionStatus> requestCameraPermission() {
    return Permission.camera.request();
  }

  @override
  Future<bool> openSettings() {
    return openAppSettings();
  }
}

class MerchantQrScanner extends StatefulWidget {
  const MerchantQrScanner({
    super.key,
    required this.onSubmitted,
    this.permissionHandler = const DeviceMerchantQrScannerPermissionHandler(),
    this.scannerViewBuilder = buildDefaultScannerView,
    this.confirmButtonLabel = 'Use QR Code',
  });

  final ValueChanged<String> onSubmitted;
  final MerchantQrScannerPermissionHandler permissionHandler;
  final MerchantQrScannerViewBuilder scannerViewBuilder;
  final String confirmButtonLabel;

  static Widget buildDefaultScannerView(
    BuildContext context,
    MobileScannerController controller,
    ValueChanged<String> onCodeDetected,
    Rect scanWindow,
    WidgetBuilder placeholderBuilder,
  ) {
    return MobileScanner(
      controller: controller,
      fit: BoxFit.cover,
      scanWindow: scanWindow,
      scanWindowUpdateThreshold: 16,
      placeholderBuilder: placeholderBuilder,
      onDetect: (capture) {
        if (capture.barcodes.isEmpty) {
          return;
        }

        final barcode = capture.barcodes.first;
        final value = extractQrCodeData(barcode.rawValue);
        if (value != null) {
          onCodeDetected(value);
        }
      },
    );
  }

  @override
  State<MerchantQrScanner> createState() => _MerchantQrScannerState();
}

class _MerchantQrScannerState extends State<MerchantQrScanner> {
  static const PermissionStatus _defaultPermissionStatus =
      PermissionStatus.denied;

  late final MobileScannerController _controller;
  bool _checkingPermission = true;
  bool _hasPermission = false;
  bool _permissionRequestedOnce = false;
  bool _showScannerPreview = false;
  String? _detectedCode;
  PermissionStatus _permissionStatus = _defaultPermissionStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(_lifecycleObserver);
    _controller = MobileScannerController(
      formats: const [BarcodeFormat.qrCode],
      detectionSpeed: DetectionSpeed.normal,
      detectionTimeoutMs: 350,
    );
    _ensurePermission();
  }

  late final WidgetsBindingObserver _lifecycleObserver =
      _MerchantQrScannerLifecycleObserver(
        onResumed: () => _ensurePermission(requestIfNeeded: false),
      );

  Future<void> _ensurePermission({bool requestIfNeeded = true}) async {
    var status = await widget.permissionHandler.cameraPermissionStatus();
    var requestedOnce = _permissionRequestedOnce;

    if (!status.isGranted && requestIfNeeded) {
      requestedOnce = true;
      status = await widget.permissionHandler.requestCameraPermission();
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _permissionStatus = status;
      _permissionRequestedOnce = requestedOnce;
      _hasPermission = status.isGranted;
      _checkingPermission = false;
    });

    if (status.isGranted) {
      _scheduleScannerPreview();
    } else if (mounted) {
      setState(() {
        _showScannerPreview = false;
      });
    }
  }

  Future<void> _scheduleScannerPreview() async {
    if (_showScannerPreview || !mounted) {
      return;
    }

    await WidgetsBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 120));

    if (!mounted || !_hasPermission) {
      return;
    }

    setState(() {
      _showScannerPreview = true;
    });
  }

  Future<void> _handlePermissionAction() async {
    if (_checkingPermission) {
      return;
    }

    if (!_permissionRequestedOnce) {
      await _ensurePermission();
      return;
    }

    await widget.permissionHandler.openSettings();
  }

  void _handleCodeDetected(String code) {
    final parsedCode = extractQrCodeData(code);
    if (parsedCode == null || !mounted) {
      return;
    }

    if (_detectedCode == parsedCode) {
      return;
    }

    setState(() {
      _detectedCode = parsedCode;
    });
  }

  void _submitDetectedCode() {
    if (_detectedCode == null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('No QR code detected yet.')),
      );
      return;
    }

    widget.onSubmitted(_detectedCode!);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_lifecycleObserver);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingPermission) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!_hasPermission) {
      return _PermissionRequestState(
        onRetry: _handlePermissionAction,
        showOpenSettings:
            _permissionRequestedOnce && !_permissionStatus.isGranted,
      );
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final overlaySize = screenWidth * 0.78;
    final overlayTop = MediaQuery.of(context).size.height * 0.16;
    final overlayLeft = (screenWidth - overlaySize) / 2;
    final scanWindow = Rect.fromLTWH(
      overlayLeft,
      overlayTop,
      overlaySize,
      overlaySize,
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        if (_showScannerPreview)
          widget.scannerViewBuilder(
            context,
            _controller,
            _handleCodeDetected,
            scanWindow,
            _buildScannerPlaceholder,
          )
        else
          _buildScannerPlaceholder(context),
        Positioned(
          top: overlayTop,
          left: overlayLeft,
          child: Container(
            key: const Key('merchant-qr-overlay'),
            width: overlaySize,
            height: overlaySize,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.greenAccent, width: 3),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            color: Colors.black.withValues(alpha: 0.76),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _detectedCode == null
                      ? 'Align the QR code inside the guide.'
                      : 'QR code detected. Review and continue.',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                ElevatedButton.icon(
                  key: const Key('merchant-qr-submit'),
                  onPressed: _submitDetectedCode,
                  icon: const Icon(Icons.verified),
                  label: Text(widget.confirmButtonLabel),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScannerPlaceholder(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Starting camera…',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class _MerchantQrScannerLifecycleObserver with WidgetsBindingObserver {
  _MerchantQrScannerLifecycleObserver({required this.onResumed});

  final VoidCallback onResumed;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      onResumed();
    }
  }
}

class _PermissionRequestState extends StatelessWidget {
  const _PermissionRequestState({
    required this.onRetry,
    required this.showOpenSettings,
  });

  final VoidCallback onRetry;
  final bool showOpenSettings;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.camera_alt_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Camera access is required to scan a QR code.',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              showOpenSettings
                  ? 'Camera access is still blocked. Open Settings to enable it.'
                  : 'Allow camera permission and then try again.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              key: const Key('merchant-qr-request-permission'),
              onPressed: onRetry,
              child: Text(
                showOpenSettings ? 'Open Settings' : 'Allow Camera Access',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<String?> showMerchantQrScanner(
  BuildContext context, {
  String title = 'Scan QR Code',
  MerchantQrScannerPermissionHandler permissionHandler =
      const DeviceMerchantQrScannerPermissionHandler(),
  MerchantQrScannerViewBuilder scannerViewBuilder =
      MerchantQrScanner.buildDefaultScannerView,
  String confirmButtonLabel = 'Use QR Code',
}) {
  return Navigator.of(context).push<String>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (routeContext) {
        return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: MerchantQrScanner(
            permissionHandler: permissionHandler,
            scannerViewBuilder: scannerViewBuilder,
            confirmButtonLabel: confirmButtonLabel,
            onSubmitted: (code) => Navigator.of(routeContext).pop(code),
          ),
        );
      },
    ),
  );
}
