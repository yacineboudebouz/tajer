import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/product.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/animated_counter.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/specific/scanner_error_view.dart';
import '../../widgets/specific/scanner_overlay.dart';
import '../products/product_form_screen.dart';
import 'cart_item_tile.dart';
import 'other_amount_cart_tile.dart';
import 'other_amount_sheet.dart';
import 'payment_screen.dart';
import 'manual_price_dialog.dart';
import 'product_not_found_dialog.dart';
import '../../widgets/common/paper_header.dart';
import '../../widgets/common/tajer_app_bar.dart';

const _scannerCardColor = Color(0xFF191D19);
const _scannerLineColor = Color(0xFFC9CFC0);
const _readyPillBg = Color(0xFF262C26);
const _readyDot = Color(0xFF8FD0A0);
const _formatLabelColor = Color(0xFF9AA08E);
const _lastScanColor = Color(0xFFB9BFA9);

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
    torchEnabled: false,
  );
  bool _isProcessing = false;
  bool _torchOn = false;
  final AudioPlayer _audioPlayer = AudioPlayer();

  String? _lastBarcode;
  String? _lastProductName;
  String? _lastFormatLabel;
  Product? _lastProduct;

  @override
  void dispose() {
    _audioPlayer.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _onBarcodeDetected(BarcodeCapture capture) async {
    if (_isProcessing) return;
    _isProcessing = true;

    try {
      final code = capture.barcodes
          .map((b) => b.rawValue)
          .where((v) => v != null && v.isNotEmpty)
          .firstOrNull;

      if (code == null) return;

      final settings = context.read<SettingsProvider>().settings;
      final productProvider = context.read<ProductProvider>();
      final cartProvider = context.read<CartProvider>();

      if (settings.vibrationFeedback) {
        final hasVibrator = await Vibration.hasVibrator();
        if (hasVibrator == true) Vibration.vibrate(duration: 100);
      }

      if (!mounted) return;

      final product = await productProvider.getProductByBarcode(code);
      if (!mounted) return;

      if (product != null) {
        final added = await cartProvider.addProductToCart(product);
        if (!added && mounted) {
          _showScanFailed();
          return;
        }
        final detected = capture.barcodes
            .where((b) => b.rawValue == code)
            .firstOrNull;
        setState(() {
          _lastBarcode = code;
          _lastProductName = product.name;
          _lastProduct = product;
          _lastFormatLabel = _formatLabel(detected?.format);
        });
        if (settings.soundFeedback) {
          await _audioPlayer.stop();
          // Beep failures must never wedge the scanner.
          try {
            await _audioPlayer.play(AssetSource('beep.mp3'));
          } catch (_) {}
        }
        // Cooldown so the same barcode isn't added multiple times.
        await Future.delayed(const Duration(seconds: 1));
      } else {
        await _showProductNotFoundDialog(code);
      }
    } catch (error) {
      // Never fail silently: a swallowed scan error is indistinguishable from
      // a scanner that simply does not work.
      debugPrint('POS scan failed: $error');
      if (mounted) _showScanFailed();
    } finally {
      if (mounted) _isProcessing = false;
    }
  }

  static String? _formatLabel(BarcodeFormat? format) {
    if (format == null) return null;
    return switch (format) {
      BarcodeFormat.ean13 => 'EAN-13',
      BarcodeFormat.ean8 => 'EAN-8',
      BarcodeFormat.upcA => 'UPC-A',
      BarcodeFormat.upcE => 'UPC-E',
      BarcodeFormat.code128 => 'CODE 128',
      BarcodeFormat.code39 => 'CODE 39',
      BarcodeFormat.code93 => 'CODE 93',
      BarcodeFormat.codabar => 'CODABAR',
      BarcodeFormat.itf => 'ITF',
      BarcodeFormat.qrCode => 'QR CODE',
      BarcodeFormat.pdf417 => 'PDF417',
      BarcodeFormat.aztec => 'AZTEC',
      BarcodeFormat.dataMatrix => 'DATA MATRIX',
      _ => format.name.toUpperCase(),
    };
  }

  /// "+ Add scan": one more unit of the last scanned product, or the manual
  /// price dialog when nothing has been scanned yet this session.
  Future<void> _onAddScanPressed() async {
    final last = _lastProduct;
    if (last == null) {
      await _showManualItemDialog();
      return;
    }
    final added = await context.read<CartProvider>().addProductToCart(last);
    if (!added && mounted) _showScanFailed();
  }

  void _showScanFailed() {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.scanFailed)),
      );
  }

  /// Pauses the camera, tolerating lifecycle errors from mobile_scanner.
  Future<void> _pauseScanner() async {
    try {
      if (_scannerController.value.isRunning) await _scannerController.stop();
    } catch (_) {}
  }

  /// Resumes the camera, tolerating lifecycle errors from mobile_scanner.
  Future<void> _resumeScanner() async {
    try {
      if (!_scannerController.value.isRunning) {
        await _scannerController.start();
      }
    } catch (_) {}
  }

  Future<void> _showProductNotFoundDialog(String barcode) async {
    await _pauseScanner();
    if (!mounted) return;

    // The "add as product" flow keeps running (product form on top) after the
    // dialog itself is dismissed, so track it and only resume the camera once
    // the whole flow is done.
    Future<void>? addProductFlow;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ProductNotFoundDialog(
        barcode: barcode,
        onAddToCart: (name, price) => context
            .read<CartProvider>()
            .addManualPriceItem(name: name, price: price),
        onAddAsProduct: () {
          addProductFlow = _createProductFromScan(barcode);
        },
      ),
    );

    if (addProductFlow != null) await addProductFlow;
    if (!mounted) return;
    await _resumeScanner();
  }

  /// Opens the product form pre-filled with the scanned barcode and, once the
  /// product is saved, adds it straight to the cart so it can be sold without
  /// scanning again.
  Future<void> _createProductFromScan(String barcode) async {
    await Navigator.push(
      context,
      detailRoute((_) => ProductFormScreen(initialBarcode: barcode)),
    );
    if (!mounted) return;

    final product = await context.read<ProductProvider>().getProductByBarcode(
      barcode,
    );
    if (!mounted || product == null) return;
    await context.read<CartProvider>().addProductToCart(product);
  }

  Future<void> _showManualItemDialog() async {
    await _withScannerPaused(() {
      return showDialog<void>(
        context: context,
        builder: (_) => ManualPriceDialog(
          onAdd: (name, price) => context
              .read<CartProvider>()
              .addManualPriceItem(name: name, price: price),
        ),
      );
    });
  }

  Future<void> _showOtherAmounts() {
    return _withScannerPaused(() => showOtherAmountSheet(context));
  }

  Future<void> _withScannerPaused(Future<void> Function() action) async {
    final shouldRestart = _scannerController.value.isRunning;
    await _pauseScanner();
    if (!mounted) return;
    try {
      await action();
    } finally {
      if (mounted && shouldRestart) {
        await _resumeScanner();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);

    return Scaffold(
      backgroundColor: paper.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _PosHeader(
              paper: paper,
              torchOn: _torchOn,
              onToggleTorch: () {
                _scannerController.toggleTorch();
                setState(() => _torchOn = !_torchOn);
              },
              onSwitchCamera: () => _scannerController.switchCamera(),
              onManualPrice: _showManualItemDialog,
            ),
            _ScannerCard(
              controller: _scannerController,
              onDetect: _onBarcodeDetected,
              readyLabel: l10n.posReadyToScan,
              formatLabel: _lastFormatLabel,
              lastScanText: _lastBarcode == null
                  ? null
                  : '$_lastBarcode · ${_lastProductName ?? ''}',
              addScanLabel: l10n.addScan,
              onAddScan: _onAddScanPressed,
            ),
            Expanded(child: _CartItemsList(onOtherAmounts: _showOtherAmounts)),
          ],
        ),
      ),
      bottomNavigationBar: const _BottomBar(),
    );
  }
}

class _PosHeader extends StatelessWidget {
  final PaperPalette paper;
  final bool torchOn;
  final VoidCallback onToggleTorch;
  final VoidCallback onSwitchCamera;
  final VoidCallback onManualPrice;

  const _PosHeader({
    required this.paper,
    required this.torchOn,
    required this.onToggleTorch,
    required this.onSwitchCamera,
    required this.onManualPrice,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final mintBg = dark ? AppColors.navPillDark : AppColors.navPill;
    final mintFg = dark ? AppColors.inkDark : AppColors.ink;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 12, 2),
      child: Row(
        children: [
          const AppBackButton(),
          const SizedBox(width: 2),
          Text(
            l10n.posRegisterTitle,
            style: paperDisplayStyle(
              context,
              size: 24,
              weight: FontWeight.w600,
              color: paper.ink,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(AppIcons.flash, size: 20),
            color: paper.ink,
            tooltip: l10n.flashlight,
            onPressed: onToggleTorch,
            style: IconButton.styleFrom(
              shape: const CircleBorder(),
              backgroundColor: torchOn ? mintBg : Colors.transparent,
              foregroundColor: torchOn ? mintFg : paper.ink,
              padding: EdgeInsets.zero,
              fixedSize: const Size(40, 40),
            ),
          ),
          IconButton(
            icon: const Icon(AppIcons.switchCamera, size: 17),
            onPressed: onSwitchCamera,
            style: IconButton.styleFrom(
              backgroundColor: mintBg,
              foregroundColor: mintFg,
              shape: const CircleBorder(),
              padding: EdgeInsets.zero,
              fixedSize: const Size(36, 36),
            ),
          ),
          IconButton(
            icon: const Icon(AppIcons.manualPrice, size: 20),
            color: paper.ink,
            tooltip: l10n.manualPrice,
            onPressed: onManualPrice,
            style: IconButton.styleFrom(
              shape: const CircleBorder(),
              padding: EdgeInsets.zero,
              fixedSize: const Size(40, 40),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerCard extends StatelessWidget {
  final MobileScannerController controller;
  final void Function(BarcodeCapture capture) onDetect;
  final String readyLabel;
  final String? formatLabel;
  final String? lastScanText;
  final String addScanLabel;
  final VoidCallback onAddScan;

  const _ScannerCard({
    required this.controller,
    required this.onDetect,
    required this.readyLabel,
    required this.formatLabel,
    required this.lastScanText,
    required this.addScanLabel,
    required this.onAddScan,
  });

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Container(
      height: 190,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      decoration: BoxDecoration(
        color: _scannerCardColor,
        borderRadius: BorderRadius.circular(22),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: MobileScanner(
              controller: controller,
              onDetect: onDetect,
              errorBuilder: (context, error, child) {
                return ScannerErrorView(
                  error: error,
                  onRetry: () => controller.start(),
                );
              },
            ),
          ),
          const Center(
            child: ScannerOverlay(
              size: 216,
              height: 104,
              color: _scannerLineColor,
            ),
          ),
          PositionedDirectional(
            top: 12,
            start: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: _readyPillBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6.5,
                    height: 6.5,
                    decoration: const BoxDecoration(
                      color: _readyDot,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    readyLabel,
                    style: TextStyle(
                      fontFamily: isAr ? 'Cairo' : 'Inter',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: _scannerLineColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (formatLabel != null)
            PositionedDirectional(
              top: 15,
              end: 14,
              child: Text(
                formatLabel!,
                style: TextStyle(
                  fontFamily: isAr ? 'Cairo' : 'Inter',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: isAr ? 0 : 0.8,
                  color: _formatLabelColor,
                ),
              ),
            ),
          if (lastScanText != null)
            PositionedDirectional(
              bottom: 17,
              start: 16,
              child: Text(
                lastScanText!,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11.5,
                  color: _lastScanColor,
                ),
              ),
            ),
          PositionedDirectional(
            bottom: 12,
            end: 12,
            child: Material(
              color: AppColors.navPill,
              borderRadius: BorderRadius.circular(999),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onAddScan,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(AppIcons.add, size: 14, color: AppColors.ink),
                      const SizedBox(width: 5),
                      Text(
                        addScanLabel,
                        style: TextStyle(
                          fontFamily: isAr ? 'Cairo' : 'Inter',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartItemsList extends StatelessWidget {
  final VoidCallback onOtherAmounts;

  const _CartItemsList({required this.onOtherAmounts});

  @override
  Widget build(BuildContext context) {
    final paper = PaperPalette.of(context);
    final items = context.watch<CartProvider>().activeCart?.items ?? const [];
    final otherEntries = items.where((item) => item.isOtherAmount).toList();
    final productEntries = items.where((item) => !item.isOtherAmount).toList();
    final itemCount = items.fold<int>(0, (sum, item) => sum + item.quantity);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CartHeader(
          paper: paper,
          itemCount: itemCount,
          onOtherAmounts: onOtherAmounts,
        ),
        Expanded(
          child: items.isEmpty
              ? EmptyState(
                  icon: AppIcons.cart,
                  message: AppLocalizations.of(context)!.emptyCart,
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount:
                      productEntries.length + (otherEntries.isEmpty ? 0 : 1),
                  itemBuilder: (context, index) {
                    final productIndex = index - (otherEntries.isEmpty ? 0 : 1);
                    final Widget row = (index == 0 && otherEntries.isNotEmpty)
                        ? OtherAmountCartTile(entries: otherEntries)
                        : CartItemTile(item: productEntries[productIndex]);
                    final totalRows =
                        productEntries.length + (otherEntries.isEmpty ? 0 : 1);
                    return Column(
                      children: [
                        row,
                        if (index < totalRows - 1)
                          Divider(height: 1, thickness: 1, color: paper.border),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Cart heading with the running item count, plus the "other amount" entry.
class _CartHeader extends StatelessWidget {
  final PaperPalette paper;
  final int itemCount;
  final VoidCallback onOtherAmounts;

  const _CartHeader({
    required this.paper,
    required this.itemCount,
    required this.onOtherAmounts,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            l10n.cart,
            style: paperDisplayStyle(
              context,
              size: 23,
              weight: FontWeight.w600,
              color: paper.ink,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '(${l10n.itemsCount(itemCount)})',
            style: paperBodyStyle(
              context,
              size: 12.5,
              weight: FontWeight.w400,
              color: paper.muted,
            ),
          ),
          const Spacer(),
          OtherAmountButton(onPressed: onOtherAmounts),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;

    return Consumer<CartProvider>(
      builder: (context, cartProvider, _) {
        final cart = cartProvider.activeCart;
        final hasItems = cart != null && cart.items.isNotEmpty;
        final total = cart?.total ?? 0;
        final payBg = hasItems ? paper.ink : paper.ink.withValues(alpha: 0.15);
        final payFg = hasItems ? paper.bg : paper.muted;

        return Container(
          decoration: BoxDecoration(
            color: paper.bg,
            border: Border(top: BorderSide(color: paper.border)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Material(
                    color: paper.card,
                    shape: CircleBorder(side: BorderSide(color: paper.border)),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: hasItems ? cartProvider.clearActiveCart : null,
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Icon(
                          AppIcons.delete,
                          size: 18,
                          color: hasItems ? paper.ink : paper.muted,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        paperSmallCaps(context, l10n.cartTotal),
                        style: paperBodyStyle(
                          context,
                          size: 10.5,
                          weight: FontWeight.w600,
                          color: paper.muted,
                          letterSpacing: paperCapsSpacing(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      AnimatedCounter(
                        value: total,
                        formatter: formatCurrency,
                        style: paperDisplayStyle(
                          context,
                          size: 25,
                          weight: FontWeight.w600,
                          color: paper.ink,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Material(
                    color: payBg,
                    borderRadius: BorderRadius.circular(999),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: hasItems
                          ? () => Navigator.push(
                              context,
                              sheetRoute((_) => const PaymentScreen()),
                            )
                          : null,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 13,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(AppIcons.payment, size: 16, color: payFg),
                            const SizedBox(width: 8),
                            Text(
                              '${l10n.pay} ${formatCurrency(total)}',
                              style: paperBodyStyle(
                                context,
                                size: 15,
                                weight: FontWeight.w600,
                                color: payFg,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
