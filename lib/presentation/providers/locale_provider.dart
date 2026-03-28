import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the currently active app locale.
/// Defaults to English. Can be switched at runtime from Settings.
final localeProvider = StateProvider<Locale>((ref) => const Locale('en'));
