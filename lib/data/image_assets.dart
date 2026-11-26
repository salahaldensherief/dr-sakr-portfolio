class ImageAssets {
  static const String root = 'assets/images/';

  // Doctor Image
  static const String doctorProfile = '${root}Gemini_Generated_Image_f1z81ef1z81ef1z8.png';

  // Case 1
  static const String case1Before = '${root}Screenshot 2026-08-14 143607.png';
  static const String case1After = '${root}Screenshot 2026-08-14 143637.png';

  // Case 2
  static const String case2Before = '${root}Screenshot 2026-08-14 143821.png';
  static const String case2After = '${root}Screenshot 2026-08-14 143843.png';

  // Case 3
  static const String case3Before = '${root}Screenshot 2026-08-14 143851.png';
  static const String case3After = '${root}Screenshot 2026-08-14 143858.png';

  // Case 4
  static const String case4Before = '${root}Screenshot 2026-08-14 143918.png';
  static const String case4After = '${root}Screenshot 2026-08-14 143935.png';

  // Case 5
  static const String case5Before = '${root}Screenshot 2026-08-14 144003.png';
  static const String case5After = '${root}Screenshot 2026-08-14 144022.png';
}

class CaseImagePair {
  final String before;
  final String after;

  const CaseImagePair({required this.before, required this.after});
}
