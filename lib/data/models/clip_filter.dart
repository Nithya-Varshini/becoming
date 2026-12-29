/// The colour looks a user can put on a clip.
///
/// The matrices use no offset column, so the preview on screen and the saved
/// video are calculated in the same way.
enum ClipFilter {
  original('Original', null),
  warm('Warm', [
    1.12, 0.04, 0, 0, 0, //
    0.02, 1.02, 0, 0, 0,
    0, 0, 0.84, 0, 0,
    0, 0, 0, 1, 0,
  ]),
  cool('Cool', [
    0.88, 0, 0, 0, 0, //
    0, 1.0, 0.02, 0, 0,
    0, 0.04, 1.12, 0, 0,
    0, 0, 0, 1, 0,
  ]),
  bright('Bright', [
    1.18, 0, 0, 0, 0, //
    0, 1.18, 0, 0, 0,
    0, 0, 1.18, 0, 0,
    0, 0, 0, 1, 0,
  ]),
  faded('Faded', [
    0.638, 0.321, 0.032, 0, 0, //
    0.096, 0.864, 0.032, 0, 0,
    0.096, 0.321, 0.574, 0, 0,
    0, 0, 0, 1, 0,
  ]),
  mono('Black and white', [
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  const ClipFilter(this.label, this.matrix);

  final String label;
  final List<double>? matrix;
}
