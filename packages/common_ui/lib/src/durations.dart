class AppDurations {
  const AppDurations();

  Duration get fast => const Duration(milliseconds: 100);
  Duration get short => const Duration(milliseconds: 200);
  Duration get medium => const Duration(milliseconds: 250);
  Duration get standard => const Duration(milliseconds: 300);
  Duration get rotation => const Duration(seconds: 1);
  Duration get shimmerDelay => const Duration(seconds: 2);
  Duration get shimmerSweep => const Duration(milliseconds: 800);
}
