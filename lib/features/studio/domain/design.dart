import 'dart:math' as math;
import 'dart:ui';

enum ModuleShape { fluid, square, dot, vertical, horizontal, diamond }

enum EyeShape { rounded, square, circle, leaf }

enum Artwork { none, image, heart, star, bolt, mark }

enum PhotoMode { logo, background }

class Design {
  const Design({
    this.shape = ModuleShape.fluid,
    this.eye = EyeShape.rounded,
    this.ink = const Color(0xff241561),
    this.end = const Color(0xff7430dc),
    this.gradient = true,
    this.paper = const Color(0xffffffff),
    this.gap = 0.08,
    this.art = Artwork.none,
    this.mode = PhotoMode.logo,
    this.size = 0.17,
    this.roundness = 0.26,
    this.opacity = 0.20,
  });

  final ModuleShape shape;
  final EyeShape eye;
  final Color ink, end, paper;
  final bool gradient;
  final Artwork art;
  final PhotoMode mode;
  final double gap, size, roundness, opacity;
  bool get hasBackdrop => art == Artwork.image && mode == PhotoMode.background;
  bool get hasLogo => art != Artwork.none && !hasBackdrop;

  // Check the lightest ink against the darkest possible background photo.
  double get contrast {
    final bg = hasBackdrop
        ? Color.lerp(paper, const Color(0xff000000), opacity)!
        : paper;
    final darkestPaper = bg.computeLuminance();
    final lightestInk = math.max(
      ink.computeLuminance(),
      (gradient ? end : ink).computeLuminance(),
    );
    return (darkestPaper + .05) / (lightestInk + .05);
  }

  Design copyWith({
    ModuleShape? shape,
    EyeShape? eye,
    Color? ink,
    Color? end,
    bool? gradient,
    Color? paper,
    double? gap,
    Artwork? art,
    PhotoMode? mode,
    double? size,
    double? roundness,
    double? opacity,
  }) => Design(
    shape: shape ?? this.shape,
    eye: eye ?? this.eye,
    ink: ink ?? this.ink,
    end: end ?? this.end,
    gradient: gradient ?? this.gradient,
    paper: paper ?? this.paper,
    gap: gap ?? this.gap,
    art: art ?? this.art,
    mode: mode ?? this.mode,
    size: size ?? this.size,
    roundness: roundness ?? this.roundness,
    opacity: opacity ?? this.opacity,
  );

  Design withPreset(Design preset) => copyWith(
    shape: preset.shape,
    eye: preset.eye,
    gap: preset.gap,
    ink: preset.ink,
    end: preset.end,
    gradient: preset.gradient,
    paper: preset.paper,
  );

  bool matches(Design preset) =>
      shape == preset.shape &&
      eye == preset.eye &&
      ink == preset.ink &&
      paper == preset.paper &&
      gradient == preset.gradient &&
      (!gradient || end == preset.end) &&
      gap == preset.gap;

  Map<String, Object> toJson() => {
    'shape': shape.name,
    'eye': eye.name,
    'ink': ink.toARGB32(),
    'end': end.toARGB32(),
    'gradient': gradient,
    'paper': paper.toARGB32(),
    'gap': gap,
    'art': art.name,
    'mode': mode.name,
    'size': size,
    'roundness': roundness,
    'opacity': opacity,
  };

  factory Design.fromJson(Map<String, dynamic> map) => Design(
    shape: ModuleShape.values.byName(map['shape']),
    eye: EyeShape.values.byName(map['eye']),
    ink: Color(map['ink']),
    end: Color(map['end']),
    gradient: map['gradient'],
    paper: Color(map['paper']),
    gap: map['gap'],
    art: Artwork.values.byName(map['art']),
    mode: PhotoMode.values.byName(map['mode']),
    size: map['size'],
    roundness: map['roundness'],
    opacity: map['opacity'],
  );
}

const presets = <String, Design>{
  'iOS': Design(),
  'Klassik': Design(
    shape: ModuleShape.square,
    eye: EyeShape.square,
    ink: Color(0xff101018),
    gradient: false,
    gap: 0,
  ),
  'Nuqta': Design(
    shape: ModuleShape.dot,
    eye: EyeShape.circle,
    ink: Color(0xff07345f),
    end: Color(0xff007e8b),
    gap: 0.04,
  ),
  'Olcha': Design(
    shape: ModuleShape.vertical,
    eye: EyeShape.leaf,
    ink: Color(0xff701042),
    end: Color(0xffd32754),
    paper: Color(0xfffff5f6),
    gap: .14,
  ),
  'Okean': Design(
    shape: ModuleShape.horizontal,
    ink: Color(0xff12326a),
    end: Color(0xff2459ea),
    paper: Color(0xfff0f7ff),
    gap: .12,
  ),
  'Zumrad': Design(
    shape: ModuleShape.fluid,
    eye: EyeShape.leaf,
    ink: Color(0xff00394a),
    end: Color(0xff008256),
    paper: Color(0xfff1fff5),
    gap: .16,
  ),
  'Anor': Design(
    shape: ModuleShape.diamond,
    eye: EyeShape.rounded,
    ink: Color(0xff5a102b),
    end: Color(0xffaf4209),
    paper: Color(0xfffff7e9),
    gap: .02,
  ),
  'Mono': Design(
    shape: ModuleShape.vertical,
    eye: EyeShape.rounded,
    ink: Color(0xff191b29),
    gradient: false,
    gap: .18,
  ),
};
