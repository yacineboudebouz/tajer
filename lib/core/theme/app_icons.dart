import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Central icon registry for the whole app.
///
/// Every screen references [AppIcons] instead of [Icons] / [CupertinoIcons],
/// so the icon set can be swapped or mixed in a single place. Currently
/// backed by Iconsax (a cohesive, modern outline set).
abstract final class AppIcons {
  AppIcons._();

  // ---- Navigation ----
  static const dashboard = Iconsax.home_2;
  static const products = Iconsax.box;
  static const sales = Iconsax.receipt_text;
  static const statistics = Iconsax.chart_2;
  static const settings = Iconsax.setting_2;

  // ---- POS / selling ----
  static const pos = Iconsax.bag;
  static const cart = Iconsax.shopping_cart;
  static const pay = Iconsax.wallet;
  static const payment = Iconsax.card;
  static const money = Iconsax.money_4;
  static const shop = Iconsax.shop;
  static const location = Iconsax.location;
  static const phone = Iconsax.call;
  static const receiptFooter = Iconsax.note_text;
  static const received = Iconsax.money_send;
  static const change = Iconsax.money_recive;

  // ---- Products ----
  static const category = Iconsax.category;
  static const addProduct = Iconsax.box_add;
  static const favorite = Iconsax.heart;
  static const barcode = Iconsax.barcode;
  static const scan = Iconsax.scan_barcode;
  static const edit = Iconsax.edit;

  // ---- Scanner ----
  static const flash = Iconsax.flash;
  static const switchCamera = Iconsax.convert;
  static const camera = Iconsax.camera;
  static const cameraOff = Iconsax.camera_slash;
  static const manualPrice = Iconsax.edit;
  static const otherAmount = Iconsax.money_add;
  static const calculator = Iconsax.calculator;

  // ---- Actions ----
  static const add = Iconsax.add;
  static const addCircle = Iconsax.add_circle;
  static const minus = Iconsax.minus;
  static const remove = Iconsax.trash;
  static const delete = Iconsax.trash;
  static const search = Iconsax.search_normal;
  static const refresh = Iconsax.refresh;
  static const close = Iconsax.close_circle;
  static const check = Iconsax.tick_circle;
  static const filter = Iconsax.filter;
  static const backspace = Iconsax.arrow_left_2;
  static const expand = Iconsax.arrow_down_1;
  static const next = Iconsax.arrow_right_3;
  static const previous = Iconsax.arrow_left_3;

  // ---- Backup / data ----
  static const backup = Iconsax.archive;
  static const export = Iconsax.export;
  static const import = Iconsax.import;
  static const upload = Iconsax.document_upload;
  static const download = Iconsax.document_download;
  static const save = Iconsax.save_2;
  static const share = Iconsax.share;
  static const whatsapp = Iconsax.whatsapp;

  // ---- Settings / security ----
  static const lock = Iconsax.lock;
  static const key = Iconsax.key;
  static const language = Iconsax.translate;
  static const globe = Iconsax.global;
  static const sun = Iconsax.sun;
  static const moon = Iconsax.moon;

  // ---- Misc ----
  static const calendar = Iconsax.calendar;
  static const receipt = Iconsax.receipt;
  static const discount = Iconsax.discount_shape;
  static const star = Iconsax.star;
  static const warning = Iconsax.warning_2;
  static const info = Iconsax.info_circle;
}
