import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';

import '../../core/theme/app_icons.dart';
import '../../core/utils/page_transitions.dart';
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
import 'manual_price_dialog.dart';
import 'other_amount_cart_tile.dart';
import 'other_amount_sheet.dart';
import 'payment_screen.dart';
import 'product_not_found_dialog.dart';
import '../../widgets/common/tajer_app_bar.dart';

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
    final theme = Theme.of(context);

    return Scaffold(
      appBar: TajerAppBar(
        title: Text(l10n.pos),
        actions: [
          IconButton(
            icon: Icon(
              AppIcons.flash,
              color: _torchOn ? theme.colorScheme.primary : null,
            ),
            onPressed: () {
              _scannerController.toggleTorch();
              setState(() => _torchOn = !_torchOn);
            },
            tooltip: l10n.flashlight,
          ),
          IconButton(
            icon: const Icon(AppIcons.switchCamera),
            onPressed: () => _scannerController.switchCamera(),
          ),
          IconButton(
            icon: const Icon(AppIcons.manualPrice),
            onPressed: _showManualItemDialog,
            tooltip: l10n.manualPrice,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Stack(
              children: [
                MobileScanner(
                  controller: _scannerController,
                  onDetect: _onBarcodeDetected,
                  errorBuilder: (context, error, child) {
                    return ScannerErrorView(
                      error: error,
                      onRetry: () => _scannerController.start(),
                    );
                  },
                ),
                Center(child: ScannerOverlay(color: theme.colorScheme.primary)),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            flex: 3,
            child: _CartItemsList(onOtherAmounts: _showOtherAmounts),
          ),
        ],
      ),
      bottomNavigationBar: const _BottomBar(),
    );
  }
}

class _CartItemsList extends StatelessWidget {
  final VoidCallback onOtherAmounts;

  const _CartItemsList({required this.onOtherAmounts});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = context.watch<CartProvider>().activeCart?.items ?? const [];
    final otherEntries = items.where((item) => item.isOtherAmount).toList();
    final productEntries = items.where((item) => !item.isOtherAmount).toList();

    if (items.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CartHeader(onOtherAmounts: onOtherAmounts),
          Expanded(
            child: EmptyState(icon: AppIcons.cart, message: l10n.emptyCart),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CartHeader(onOtherAmounts: onOtherAmounts),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemCount: productEntries.length + (otherEntries.isEmpty ? 0 : 1),
            itemBuilder: (context, index) {
              if (index == 0 && otherEntries.isNotEmpty) {
                return OtherAmountCartTile(entries: otherEntries);
              }
              final productIndex = index - (otherEntries.isEmpty ? 0 : 1);
              return CartItemTile(item: productEntries[productIndex]);
            },
          ),
        ),
      ],
    );
  }
}

/// Cart heading plus the "other amount" entry point, which used to float on
/// top of the live camera preview.
class _CartHeader extends StatelessWidget {
  final VoidCallback onOtherAmounts;

  const _CartHeader({required this.onOtherAmounts});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
      child: Row(
        children: [
          Text(
            l10n.cart,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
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
    final theme = Theme.of(context);
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;

    return Consumer<CartProvider>(
      builder: (context, cartProvider, _) {
        final cart = cartProvider.activeCart;
        final hasItems = cart != null && cart.items.isNotEmpty;

        return SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(AppIcons.delete),
                  onPressed: hasItems ? cartProvider.clearActiveCart : null,
                  tooltip: l10n.clearCart,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.cartTotal, style: theme.textTheme.bodySmall),
                      AnimatedCounter(
                        value: cart?.total ?? 0,
                        formatter: formatCurrency,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: hasItems
                      ? () => Navigator.push(
                          context,
                          sheetRoute((_) => const PaymentScreen()),
                        )
                      : null,
                  icon: const Icon(AppIcons.payment),
                  label: Text(l10n.pay),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
