import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';

import '../../core/theme/app_icons.dart';
import '../../core/utils/animation_utils.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/cart_item.dart';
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
import 'payment_screen.dart';
import 'product_not_found_dialog.dart';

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

    final code = capture.barcodes
        .map((b) => b.rawValue)
        .where((v) => v != null && v.isNotEmpty)
        .firstOrNull;

    if (code == null) {
      _isProcessing = false;
      return;
    }

    final settings = context.read<SettingsProvider>().settings;
    final productProvider = context.read<ProductProvider>();
    final cartProvider = context.read<CartProvider>();

    if (settings.vibrationFeedback) {
      final hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator == true) Vibration.vibrate(duration: 100);
    }

    if (!mounted) {
      _isProcessing = false;
      return;
    }

    final product = productProvider.products
        .where((p) => p.barcode == code)
        .firstOrNull;

    if (product != null) {
      await cartProvider.addProductToCart(product);
      if (settings.soundFeedback) {
        await _audioPlayer.stop();
        await _audioPlayer.play(AssetSource('beep.mp3'));
      }
      // Cooldown so the same barcode isn't added multiple times.
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) _isProcessing = false;
      });
    } else {
      await _showProductNotFoundDialog(code);
      _isProcessing = false;
    }
  }

  Future<void> _showProductNotFoundDialog(String barcode) async {
    await _scannerController.stop();
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ProductNotFoundDialog(
        barcode: barcode,
        onAddToCart: (name, price) => context
            .read<CartProvider>()
            .addManualPriceItem(name: name, price: price),
        onAddAsProduct: () => Navigator.push(
          context,
          fadeSlideRoute((_) => ProductFormScreen(initialBarcode: barcode)),
        ),
      ),
    );

    if (!_scannerController.value.isRunning) {
      await _scannerController.start();
    }
    _isProcessing = false;
  }

  void _showManualItemDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => ManualPriceDialog(
        onAdd: (name, price) => context.read<CartProvider>().addManualPriceItem(
          name: name,
          price: price,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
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
                Center(
                  child: ScannerOverlay(color: theme.colorScheme.primary),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          const Expanded(flex: 3, child: _CartItemsList()),
        ],
      ),
      bottomNavigationBar: const _BottomBar(),
    );
  }
}

class _CartItemsList extends StatefulWidget {
  const _CartItemsList();

  @override
  State<_CartItemsList> createState() => _CartItemsListState();
}

class _CartItemsListState extends State<_CartItemsList> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  List<CartItem> _items = [];
  bool _initialized = false;
  List<CartItem> _pendingSync = const [];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cart = context.watch<CartProvider>().activeCart;
    final providerItems = cart?.items ?? const <CartItem>[];

    if (!_initialized) {
      _items = List.of(providerItems);
      _initialized = true;
    } else if (!_listIdEquals(_items, providerItems) && _pendingSync.isEmpty) {
      _pendingSync = providerItems;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _sync(_pendingSync);
        _pendingSync = const [];
      });
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        if (_items.isEmpty)
          EmptyState(
            icon: AppIcons.cart,
            message: l10n.emptyCart,
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_items.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  l10n.cart,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            Expanded(
              child: AnimatedList(
                key: _listKey,
                initialItemCount: _items.length,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemBuilder: (context, index, animation) => CartAnimatedTile(
                  item: _items[index],
                  animation: animation,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _sync(List<CartItem> newList) {
    final state = _listKey.currentState;
    if (state == null) return;
    final reduce = context.reduceMotion;
    final duration = reduce ? Duration.zero : const Duration(milliseconds: 300);

    // Removals (high index to low) for items no longer present.
    final newIds = {for (final e in newList) e.id};
    for (var i = _items.length - 1; i >= 0; i--) {
      if (!newIds.contains(_items[i].id)) {
        final removed = _items.removeAt(i);
        state.removeItem(
          i,
          (ctx, anim) => CartAnimatedTile(item: removed, animation: anim),
          duration: duration,
        );
      }
    }

    // Insertions + in-place updates.
    for (var i = 0; i < newList.length; i++) {
      final idx = _items.indexWhere((e) => e.id == newList[i].id);
      if (idx == -1) {
        _items.insert(i, newList[i]);
        state.insertItem(i, duration: duration);
      } else {
        _items[idx] = newList[i];
      }
    }

    if (mounted) setState(() {});
  }

  bool _listIdEquals(List<CartItem> a, List<CartItem> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id || a[i].quantity != b[i].quantity) return false;
    }
    return true;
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
                          fadeSlideRoute((_) => const PaymentScreen()),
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
