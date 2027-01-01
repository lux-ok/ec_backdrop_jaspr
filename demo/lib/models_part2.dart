// models_part2.dart

import 'package:ec_backdrop_jaspr/ec_backdrop_jaspr.dart';
import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'demo_controls.dart';
import 'demo_model.dart';

const List<EcColorPreset> _kPetalPalettes = [
  EcColorPreset('Sakura', [
    Color.rgba(249, 168, 212, 0.85),
    Color.rgba(244, 114, 182, 0.78),
    Color.rgba(254, 205, 211, 0.72),
  ]),
  EcColorPreset('Autumn', [
    Color.rgba(249, 115, 22, 0.85),
    Color.rgba(245, 158, 11, 0.8),
    Color.rgba(220, 38, 38, 0.72),
  ]),
];

class EcPetalsDemoModel extends EcDemoModel {
  EcPetalsDemoModel({super.controller});
  int paletteIdx = 0;
  int petalCount = EcSimPetalsDefaults.petalCount;
  EcPetalShape shape = EcSimPetalsDefaults.shape;
  double petalSize = EcSimPetalsDefaults.petalSize;
  double wind = EcSimPetalsDefaults.wind;
  double speed = EcSimPetalsDefaults.speed;

  @override
  String get name => 'Petals';
  @override
  String get factoryName => 'petals';
  @override
  String get summary => '3D tumbling falling petals and leaves with wind.';

  @override
  Component buildBackdrop() => EcBackdrop.petals(
    petalCount: petalCount,
    colors: _kPetalPalettes[paletteIdx].colors,
    shape: shape,
    petalSize: petalSize,
    wind: wind,
    speed: speed,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoPalettePicker(
      label: 'Palette',
      presets: _kPetalPalettes,
      selectedIndex: paletteIdx,
      onSelected: (v) {
        paletteIdx = v;
        onChanged();
      },
    ),
    demoChoices<EcPetalShape>(
      label: 'Shape',
      value: shape,
      options: EcPetalShape.values,
      labelOf: (o) => o.name,
      onChanged: (v) {
        shape = v;
        onChanged();
      },
    ),
    demoIntSlider(
      label: 'Count',
      value: petalCount,
      min: 10,
      max: 100,
      onChanged: (v) {
        petalCount = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Size',
      value: petalSize,
      min: 5.0,
      max: 18.0,
      step: 0.5,
      format: (v) => '${v.toStringAsFixed(1)}px',
      onChanged: (v) {
        petalSize = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Wind',
      value: wind,
      min: -2.0,
      max: 2.0,
      step: 0.1,
      onChanged: (v) {
        wind = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Speed',
      value: speed,
      min: 0.0,
      max: 2.5,
      onChanged: (v) {
        speed = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if (petalCount != EcSimPetalsDefaults.petalCount)
      'petalCount': '$petalCount',
    if (shape != EcSimPetalsDefaults.shape)
      'shape': 'EcPetalShape.${shape.name}',
    if ((petalSize - EcSimPetalsDefaults.petalSize).abs() > 0.1)
      'petalSize': petalSize.toStringAsFixed(1),
    if ((wind - EcSimPetalsDefaults.wind).abs() > 0.05)
      'wind': wind.toStringAsFixed(1),
    if ((speed - EcSimPetalsDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
    if (paletteIdx != 0)
      'colors': fmtColorList(_kPetalPalettes[paletteIdx].colors),
  });

  @override
  void reset() {
    super.reset();
    paletteIdx = 0;
    petalCount = EcSimPetalsDefaults.petalCount;
    shape = EcSimPetalsDefaults.shape;
    petalSize = EcSimPetalsDefaults.petalSize;
    wind = EcSimPetalsDefaults.wind;
    speed = EcSimPetalsDefaults.speed;
  }
}

class EcPlexusDemoModel extends EcDemoModel {
  EcPlexusDemoModel({super.controller});
  int nodeCount = EcSimPlexusDefaults.nodeCount;
  double maxDistance = EcSimPlexusDefaults.maxDistance;
  double nodeRadius = EcSimPlexusDefaults.nodeRadius;
  double speed = EcSimPlexusDefaults.speed;

  @override
  String get name => 'Plexus';
  @override
  String get factoryName => 'plexus';
  @override
  String get summary =>
      'Spatial-hashed constellation network with faded edges.';

  @override
  Component buildBackdrop() => EcBackdrop.plexus(
    nodeCount: nodeCount,
    maxDistance: maxDistance,
    nodeRadius: nodeRadius,
    speed: speed,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoIntSlider(
      label: 'Nodes',
      value: nodeCount,
      min: 16,
      max: 120,
      onChanged: (v) {
        nodeCount = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Link Distance',
      value: maxDistance,
      min: 50.0,
      max: 200.0,
      step: 5.0,
      format: (v) => '${v.round()}px',
      onChanged: (v) {
        maxDistance = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Node Radius',
      value: nodeRadius,
      min: 1.0,
      max: 5.0,
      step: 0.2,
      onChanged: (v) {
        nodeRadius = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Speed',
      value: speed,
      min: 0.0,
      max: 2.5,
      onChanged: (v) {
        speed = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if (nodeCount != EcSimPlexusDefaults.nodeCount) 'nodeCount': '$nodeCount',
    if ((maxDistance - EcSimPlexusDefaults.maxDistance).abs() > 1.0)
      'maxDistance': maxDistance.round().toString(),
    if ((nodeRadius - EcSimPlexusDefaults.nodeRadius).abs() > 0.05)
      'nodeRadius': nodeRadius.toStringAsFixed(1),
    if ((speed - EcSimPlexusDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
  });

  @override
  void reset() {
    super.reset();
    nodeCount = EcSimPlexusDefaults.nodeCount;
    maxDistance = EcSimPlexusDefaults.maxDistance;
    nodeRadius = EcSimPlexusDefaults.nodeRadius;
    speed = EcSimPlexusDefaults.speed;
  }
}

const List<EcSingleColorPreset> _kRadarColors = [
  EcSingleColorPreset('Emerald', Color.rgba(52, 211, 153, 1.0)),
  EcSingleColorPreset('Cyan', Color.rgba(56, 189, 248, 1.0)),
  EcSingleColorPreset('Amber', Color.rgba(251, 191, 36, 1.0)),
];

class EcRadarDemoModel extends EcDemoModel {
  EcRadarDemoModel({super.controller});
  int colorIdx = 0;
  int ringCount = EcSimRadarDefaults.ringCount;
  int blipCount = EcSimRadarDefaults.blipCount;
  double speed = EcSimRadarDefaults.speed;
  bool showCrosshair = EcSimRadarDefaults.showCrosshair;

  @override
  String get name => 'Radar';
  @override
  String get factoryName => 'radar';
  @override
  String get summary => 'Rotating sweep beam with decaying phosphor blips.';

  @override
  Component buildBackdrop() => EcBackdrop.radar(
    color: _kRadarColors[colorIdx].color,
    ringCount: ringCount,
    blipCount: blipCount,
    speed: speed,
    showCrosshair: showCrosshair,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoColorPicker(
      label: 'Color',
      presets: _kRadarColors,
      selectedIndex: colorIdx,
      onSelected: (v) {
        colorIdx = v;
        onChanged();
      },
    ),
    demoIntSlider(
      label: 'Rings',
      value: ringCount,
      min: 1,
      max: 8,
      onChanged: (v) {
        ringCount = v;
        onChanged();
      },
    ),
    demoIntSlider(
      label: 'Blips',
      value: blipCount,
      min: 0,
      max: 30,
      onChanged: (v) {
        blipCount = v;
        onChanged();
      },
    ),
    demoToggle(
      label: 'Crosshair',
      value: showCrosshair,
      onChanged: (v) {
        showCrosshair = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Speed',
      value: speed,
      min: 0.0,
      max: 3.5,
      onChanged: (v) {
        speed = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if (colorIdx != 0) 'color': fmtColor(_kRadarColors[colorIdx].color),
    if (ringCount != EcSimRadarDefaults.ringCount) 'ringCount': '$ringCount',
    if (blipCount != EcSimRadarDefaults.blipCount) 'blipCount': '$blipCount',
    if (showCrosshair != EcSimRadarDefaults.showCrosshair)
      'showCrosshair': '$showCrosshair',
    if ((speed - EcSimRadarDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
  });

  @override
  void reset() {
    super.reset();
    colorIdx = 0;
    ringCount = EcSimRadarDefaults.ringCount;
    blipCount = EcSimRadarDefaults.blipCount;
    speed = EcSimRadarDefaults.speed;
    showCrosshair = EcSimRadarDefaults.showCrosshair;
  }
}

class EcRainDemoModel extends EcDemoModel {
  EcRainDemoModel({super.controller});
  int dropCount = EcSimRainDefaults.dropCount;
  double angle = EcSimRainDefaults.angle;
  double speed = EcSimRainDefaults.speed;
  bool showSplashes = EcSimRainDefaults.showSplashes;

  @override
  String get name => 'Rain';
  @override
  String get factoryName => 'rain';
  @override
  String get summary => 'Slanted parallax rain streaks with ground splashes.';

  @override
  Component buildBackdrop() => EcBackdrop.rain(
    dropCount: dropCount,
    angle: angle,
    speed: speed,
    showSplashes: showSplashes,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoIntSlider(
      label: 'Drops',
      value: dropCount,
      min: 20,
      max: 240,
      step: 5,
      onChanged: (v) {
        dropCount = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Slant Angle',
      value: angle,
      min: -0.6,
      max: 0.6,
      step: 0.04,
      format: (v) => '${v.toStringAsFixed(2)} rad',
      onChanged: (v) {
        angle = v;
        onChanged();
      },
    ),
    demoToggle(
      label: 'Splashes',
      value: showSplashes,
      onChanged: (v) {
        showSplashes = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Speed',
      value: speed,
      min: 0.0,
      max: 2.5,
      onChanged: (v) {
        speed = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if (dropCount != EcSimRainDefaults.dropCount) 'dropCount': '$dropCount',
    if ((angle - EcSimRainDefaults.angle).abs() > 0.01)
      'angle': angle.toStringAsFixed(2),
    if (showSplashes != EcSimRainDefaults.showSplashes)
      'showSplashes': '$showSplashes',
    if ((speed - EcSimRainDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
  });

  @override
  void reset() {
    super.reset();
    dropCount = EcSimRainDefaults.dropCount;
    angle = EcSimRainDefaults.angle;
    speed = EcSimRainDefaults.speed;
    showSplashes = EcSimRainDefaults.showSplashes;
  }
}

const List<EcSimAlignment> _kAlignChoices = [
  EcSimAlignment.center,
  EcSimAlignment.topLeft,
  EcSimAlignment.topRight,
  EcSimAlignment.bottomLeft,
  EcSimAlignment.bottomRight,
];

String _alignLabel(EcSimAlignment a) {
  if (a == EcSimAlignment.center) return 'Center';
  if (a == EcSimAlignment.topLeft) return 'TL';
  if (a == EcSimAlignment.topRight) return 'TR';
  if (a == EcSimAlignment.bottomLeft) return 'BL';
  if (a == EcSimAlignment.bottomRight) return 'BR';
  return 'Custom';
}

class EcRippleDemoModel extends EcDemoModel {
  EcRippleDemoModel({super.controller});
  EcSimAlignment center = EcSimAlignment.center;
  int ringCount = EcSimRippleDefaults.ringCount;
  bool fill = EcSimRippleDefaults.fill;
  double speed = EcSimRippleDefaults.speed;

  @override
  String get name => 'Ripple';
  @override
  String get factoryName => 'ripple';
  @override
  String get summary => 'Expanding concentric sonar and water ripples.';

  @override
  Component buildBackdrop() => EcBackdrop.ripple(
    center: center,
    ringCount: ringCount,
    fill: fill,
    speed: speed,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoChoices<EcSimAlignment>(
      label: 'Center',
      value: center,
      options: _kAlignChoices,
      labelOf: _alignLabel,
      onChanged: (v) {
        center = v;
        onChanged();
      },
    ),
    demoIntSlider(
      label: 'Rings',
      value: ringCount,
      min: 1,
      max: 10,
      onChanged: (v) {
        ringCount = v;
        onChanged();
      },
    ),
    demoToggle(
      label: 'Filled',
      value: fill,
      onChanged: (v) {
        fill = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Speed',
      value: speed,
      min: 0.0,
      max: 1.5,
      onChanged: (v) {
        speed = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if (center != EcSimAlignment.center) 'center': fmtAlignment(center),
    if (ringCount != EcSimRippleDefaults.ringCount) 'ringCount': '$ringCount',
    if (fill != EcSimRippleDefaults.fill) 'fill': '$fill',
    if ((speed - EcSimRippleDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
  });

  @override
  void reset() {
    super.reset();
    center = EcSimAlignment.center;
    ringCount = EcSimRippleDefaults.ringCount;
    fill = EcSimRippleDefaults.fill;
    speed = EcSimRippleDefaults.speed;
  }
}

class EcSnowDemoModel extends EcDemoModel {
  EcSnowDemoModel({super.controller});
  int flakeCount = EcSimSnowDefaults.flakeCount;
  double wind = EcSimSnowDefaults.wind;
  double maxRadius = EcSimSnowDefaults.maxRadius;
  double speed = EcSimSnowDefaults.speed;

  @override
  String get name => 'Snow';
  @override
  String get factoryName => 'snow';
  @override
  String get summary => 'Depth-bucketed falling snowflakes with soft halos.';

  @override
  Component buildBackdrop() => EcBackdrop.snow(
    flakeCount: flakeCount,
    wind: wind,
    maxRadius: maxRadius,
    speed: speed,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoIntSlider(
      label: 'Flakes',
      value: flakeCount,
      min: 20,
      max: 220,
      step: 5,
      onChanged: (v) {
        flakeCount = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Wind',
      value: wind,
      min: -2.0,
      max: 2.0,
      step: 0.1,
      onChanged: (v) {
        wind = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Max Radius',
      value: maxRadius,
      min: 1.5,
      max: 6.5,
      step: 0.25,
      onChanged: (v) {
        maxRadius = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Speed',
      value: speed,
      min: 0.0,
      max: 2.5,
      onChanged: (v) {
        speed = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if (flakeCount != EcSimSnowDefaults.flakeCount) 'flakeCount': '$flakeCount',
    if ((wind - EcSimSnowDefaults.wind).abs() > 0.05)
      'wind': wind.toStringAsFixed(1),
    if ((maxRadius - EcSimSnowDefaults.maxRadius).abs() > 0.1)
      'maxRadius': maxRadius.toStringAsFixed(1),
    if ((speed - EcSimSnowDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
  });

  @override
  void reset() {
    super.reset();
    flakeCount = EcSimSnowDefaults.flakeCount;
    wind = EcSimSnowDefaults.wind;
    maxRadius = EcSimSnowDefaults.maxRadius;
    speed = EcSimSnowDefaults.speed;
  }
}

class EcStarfieldDemoModel extends EcDemoModel {
  EcStarfieldDemoModel({super.controller});
  int starCount = EcSimStarfieldDefaults.starCount;
  double speed = EcSimStarfieldDefaults.speed;
  double twinkleSpeed = EcSimStarfieldDefaults.twinkleSpeed;
  bool showGlint = EcSimStarfieldDefaults.showGlint;

  @override
  String get name => 'Starfield';
  @override
  String get factoryName => 'starfield';
  @override
  String get summary => 'Drifting twinkling stars with cross-glint rays.';

  @override
  Component buildBackdrop() => EcBackdrop.starfield(
    starCount: starCount,
    speed: speed,
    twinkleSpeed: twinkleSpeed,
    showGlint: showGlint,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoIntSlider(
      label: 'Stars',
      value: starCount,
      min: 20,
      max: 240,
      step: 5,
      onChanged: (v) {
        starCount = v;
        onChanged();
      },
    ),
    demoToggle(
      label: 'Glint Rays',
      value: showGlint,
      onChanged: (v) {
        showGlint = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Drift Speed',
      value: speed,
      min: 0.0,
      max: 2.0,
      onChanged: (v) {
        speed = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Twinkle Speed',
      value: twinkleSpeed,
      min: 0.0,
      max: 4.0,
      step: 0.1,
      onChanged: (v) {
        twinkleSpeed = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if (starCount != EcSimStarfieldDefaults.starCount)
      'starCount': '$starCount',
    if (showGlint != EcSimStarfieldDefaults.showGlint)
      'showGlint': '$showGlint',
    if ((speed - EcSimStarfieldDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
    if ((twinkleSpeed - EcSimStarfieldDefaults.twinkleSpeed).abs() > 0.05)
      'twinkleSpeed': twinkleSpeed.toStringAsFixed(1),
  });

  @override
  void reset() {
    super.reset();
    starCount = EcSimStarfieldDefaults.starCount;
    speed = EcSimStarfieldDefaults.speed;
    twinkleSpeed = EcSimStarfieldDefaults.twinkleSpeed;
    showGlint = EcSimStarfieldDefaults.showGlint;
  }
}

class EcTopographicDemoModel extends EcDemoModel {
  EcTopographicDemoModel({super.controller});
  int levelCount = EcSimTopographicDefaults.levelCount;
  double resolution = 20.0;
  double strokeWidth = EcSimTopographicDefaults.strokeWidth;
  double speed = EcSimTopographicDefaults.speed;

  @override
  String get name => 'Topographic';
  @override
  String get factoryName => 'topographic';
  @override
  String get summary =>
      'Animated elevation contour lines via Marching Squares.';

  @override
  Component buildBackdrop() => EcBackdrop.topographic(
    levelCount: levelCount,
    resolution: resolution,
    strokeWidth: strokeWidth,
    speed: speed,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoIntSlider(
      label: 'Levels',
      value: levelCount,
      min: 2,
      max: 14,
      onChanged: (v) {
        levelCount = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Resolution',
      value: resolution,
      min: 10.0,
      max: 36.0,
      step: 2.0,
      format: (v) => '${v.round()}px',
      onChanged: (v) {
        resolution = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Stroke Width',
      value: strokeWidth,
      min: 0.5,
      max: 3.0,
      step: 0.25,
      onChanged: (v) {
        strokeWidth = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Speed',
      value: speed,
      min: 0.0,
      max: 1.5,
      onChanged: (v) {
        speed = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if (levelCount != EcSimTopographicDefaults.levelCount)
      'levelCount': '$levelCount',
    if ((resolution - EcSimTopographicDefaults.resolution).abs() > 0.5)
      'resolution': resolution.round().toString(),
    if ((strokeWidth - EcSimTopographicDefaults.strokeWidth).abs() > 0.05)
      'strokeWidth': strokeWidth.toStringAsFixed(2),
    if ((speed - EcSimTopographicDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
  });

  @override
  void reset() {
    super.reset();
    levelCount = EcSimTopographicDefaults.levelCount;
    resolution = 20.0;
    strokeWidth = EcSimTopographicDefaults.strokeWidth;
    speed = EcSimTopographicDefaults.speed;
  }
}

class EcTvNoiseDemoModel extends EcDemoModel {
  EcTvNoiseDemoModel({super.controller});
  double fps = EcSimTvNoiseDefaults.fps;
  double density = EcSimTvNoiseDefaults.density;
  double pointSize = EcSimTvNoiseDefaults.pointSize;
  bool showScanlines = EcSimTvNoiseDefaults.showScanlines;

  @override
  String get name => 'TV Noise';
  @override
  String get factoryName => 'tvNoise';
  @override
  String get summary => 'Vintage CRT static grain and horizontal scanlines.';

  @override
  Component buildBackdrop() => EcBackdrop.tvNoise(
    fps: fps,
    density: density,
    pointSize: pointSize,
    showScanlines: showScanlines,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoSlider(
      label: 'FPS',
      value: fps,
      min: 0.0,
      max: 60.0,
      step: 2.0,
      format: (v) => '${v.round()} fps',
      onChanged: (v) {
        fps = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Density',
      value: density,
      min: 0.2,
      max: 2.0,
      step: 0.1,
      onChanged: (v) {
        density = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Point Size',
      value: pointSize,
      min: 1.0,
      max: 4.0,
      step: 0.2,
      onChanged: (v) {
        pointSize = v;
        onChanged();
      },
    ),
    demoToggle(
      label: 'Scanlines',
      value: showScanlines,
      onChanged: (v) {
        showScanlines = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if ((fps - EcSimTvNoiseDefaults.fps).abs() > 0.5)
      'fps': fps.round().toString(),
    if ((density - EcSimTvNoiseDefaults.density).abs() > 0.05)
      'density': density.toStringAsFixed(1),
    if ((pointSize - EcSimTvNoiseDefaults.pointSize).abs() > 0.05)
      'pointSize': pointSize.toStringAsFixed(1),
    if (showScanlines != EcSimTvNoiseDefaults.showScanlines)
      'showScanlines': '$showScanlines',
  });

  @override
  void reset() {
    super.reset();
    fps = EcSimTvNoiseDefaults.fps;
    density = EcSimTvNoiseDefaults.density;
    pointSize = EcSimTvNoiseDefaults.pointSize;
    showScanlines = EcSimTvNoiseDefaults.showScanlines;
  }
}

class EcWarpDemoModel extends EcDemoModel {
  EcWarpDemoModel({super.controller});
  int starCount = EcSimWarpDefaults.starCount;
  double speed = EcSimWarpDefaults.speed;
  double streakLength = EcSimWarpDefaults.streakLength;

  @override
  String get name => 'Warp';
  @override
  String get factoryName => 'warp';
  @override
  String get summary => '3D hyperspace perspective star-streak tunnel.';

  @override
  Component buildBackdrop() => EcBackdrop.warp(
    starCount: starCount,
    speed: speed,
    streakLength: streakLength,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoIntSlider(
      label: 'Stars',
      value: starCount,
      min: 30,
      max: 240,
      step: 5,
      onChanged: (v) {
        starCount = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Streak Length',
      value: streakLength,
      min: 0.3,
      max: 2.5,
      step: 0.1,
      onChanged: (v) {
        streakLength = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Speed',
      value: speed,
      min: 0.0,
      max: 3.0,
      onChanged: (v) {
        speed = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if (starCount != EcSimWarpDefaults.starCount) 'starCount': '$starCount',
    if ((streakLength - EcSimWarpDefaults.streakLength).abs() > 0.05)
      'streakLength': streakLength.toStringAsFixed(1),
    if ((speed - EcSimWarpDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
  });

  @override
  void reset() {
    super.reset();
    starCount = EcSimWarpDefaults.starCount;
    speed = EcSimWarpDefaults.speed;
    streakLength = EcSimWarpDefaults.streakLength;
  }
}

class EcWaveDemoModel extends EcDemoModel {
  EcWaveDemoModel({super.controller});
  double amplitude = EcSimWaveDefaults.amplitude;
  double heightFactor = EcSimWaveDefaults.heightFactor;
  double frequency = EcSimWaveDefaults.frequency;
  double speed = EcSimWaveDefaults.speed;

  @override
  String get name => 'Wave';
  @override
  String get factoryName => 'wave';
  @override
  String get summary => 'Layered translucent fluid sine-wave horizons.';

  @override
  Component buildBackdrop() => EcBackdrop.wave(
    amplitude: amplitude,
    heightFactor: heightFactor,
    frequency: frequency,
    speed: speed,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoSlider(
      label: 'Amplitude',
      value: amplitude,
      min: 0.0,
      max: 80.0,
      step: 2.0,
      format: (v) => '${v.round()}px',
      onChanged: (v) {
        amplitude = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Height Factor',
      value: heightFactor,
      min: 0.1,
      max: 0.9,
      onChanged: (v) {
        heightFactor = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Frequency',
      value: frequency,
      min: 0.5,
      max: 4.0,
      step: 0.1,
      onChanged: (v) {
        frequency = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Speed',
      value: speed,
      min: 0.0,
      max: 2.5,
      onChanged: (v) {
        speed = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if ((amplitude - EcSimWaveDefaults.amplitude).abs() > 0.5)
      'amplitude': amplitude.round().toString(),
    if ((heightFactor - EcSimWaveDefaults.heightFactor).abs() > 0.02)
      'heightFactor': heightFactor.toStringAsFixed(2),
    if ((frequency - EcSimWaveDefaults.frequency).abs() > 0.05)
      'frequency': frequency.toStringAsFixed(1),
    if ((speed - EcSimWaveDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
  });

  @override
  void reset() {
    super.reset();
    amplitude = EcSimWaveDefaults.amplitude;
    heightFactor = EcSimWaveDefaults.heightFactor;
    frequency = EcSimWaveDefaults.frequency;
    speed = EcSimWaveDefaults.speed;
  }
}

// ---------------------------------------------------------------------------
// Static CSS/SVG Backdrops (3)
// ---------------------------------------------------------------------------

class EcBlurDemoModel extends EcDemoModel {
  EcBlurDemoModel() : super(controller: null);
  double sigma = EcSimBlurDefaults.sigmaX;
  bool tinted = true;

  @override
  String get name => 'Blur';
  @override
  String get factoryName => 'blur';
  @override
  String get summary => 'SSR-safe CSS frosted-glass backdrop-filter blur.';

  @override
  Component buildBackdrop() => EcBackdrop.blur(
    sigmaX: sigma,
    color: tinted ? const Color.rgba(15, 23, 42, 0.28) : null,
    opacity: opacity,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoSlider(
      label: 'Blur Sigma',
      value: sigma,
      min: 0.0,
      max: 32.0,
      step: 1.0,
      format: (v) => '${v.round()}px',
      onChanged: (v) {
        sigma = v;
        onChanged();
      },
    ),
    demoToggle(
      label: 'Subtle Tint',
      value: tinted,
      onChanged: (v) {
        tinted = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if ((sigma - EcSimBlurDefaults.sigmaX).abs() > 0.5)
      'sigmaX': sigma.round().toString(),
    if (tinted) 'color': "Color('rgba(15, 23, 42, 0.28)')",
  });

  @override
  void reset() {
    super.reset();
    sigma = EcSimBlurDefaults.sigmaX;
    tinted = true;
  }
}

class EcGridDemoModel extends EcDemoModel {
  EcGridDemoModel() : super(controller: null);
  EcGridPattern pattern = EcSimGridDefaults.pattern;
  double spacing = EcSimGridDefaults.spacing;
  double strokeWidth = EcSimGridDefaults.strokeWidth;
  double dotRadius = EcSimGridDefaults.dotRadius;

  @override
  String get name => 'Grid';
  @override
  String get factoryName => 'grid';
  @override
  String get summary => 'Repeating inline SVG dots, hairline grid, or crosses.';

  @override
  Component buildBackdrop() => EcBackdrop.grid(
    pattern: pattern,
    spacing: spacing,
    strokeWidth: strokeWidth,
    dotRadius: dotRadius,
    opacity: opacity,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoChoices<EcGridPattern>(
      label: 'Pattern',
      value: pattern,
      options: EcGridPattern.values,
      labelOf: (o) => o.name,
      onChanged: (v) {
        pattern = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Spacing',
      value: spacing,
      min: 12.0,
      max: 64.0,
      step: 2.0,
      format: (v) => '${v.round()}px',
      onChanged: (v) {
        spacing = v;
        onChanged();
      },
    ),
    if (pattern == EcGridPattern.dots)
      demoSlider(
        label: 'Dot Radius',
        value: dotRadius,
        min: 0.6,
        max: 4.5,
        step: 0.2,
        onChanged: (v) {
          dotRadius = v;
          onChanged();
        },
      )
    else
      demoSlider(
        label: 'Stroke Width',
        value: strokeWidth,
        min: 0.5,
        max: 3.0,
        step: 0.25,
        onChanged: (v) {
          strokeWidth = v;
          onChanged();
        },
      ),
  ];

  @override
  String buildCode() => formatCall({
    if (pattern != EcSimGridDefaults.pattern)
      'pattern': 'EcGridPattern.${pattern.name}',
    if ((spacing - EcSimGridDefaults.spacing).abs() > 0.5)
      'spacing': spacing.round().toString(),
    if (pattern == EcGridPattern.dots &&
        (dotRadius - EcSimGridDefaults.dotRadius).abs() > 0.05)
      'dotRadius': dotRadius.toStringAsFixed(1),
    if (pattern != EcGridPattern.dots &&
        (strokeWidth - EcSimGridDefaults.strokeWidth).abs() > 0.05)
      'strokeWidth': strokeWidth.toStringAsFixed(2),
  });

  @override
  void reset() {
    super.reset();
    pattern = EcSimGridDefaults.pattern;
    spacing = EcSimGridDefaults.spacing;
    strokeWidth = EcSimGridDefaults.strokeWidth;
    dotRadius = EcSimGridDefaults.dotRadius;
  }
}

class EcVignetteDemoModel extends EcDemoModel {
  EcVignetteDemoModel() : super(controller: null);
  EcSimAlignment center = EcSimAlignment.center;
  double radius = EcSimVignetteDefaults.radius;
  double innerStop = EcSimVignetteDefaults.innerStop;
  double outerStop = EcSimVignetteDefaults.outerStop;

  @override
  String get name => 'Vignette';
  @override
  String get factoryName => 'vignette';
  @override
  String get summary => 'SSR-safe CSS radial-gradient edge shading.';

  @override
  Component buildBackdrop() => EcBackdrop.vignette(
    center: center,
    radius: radius,
    innerStop: innerStop,
    outerStop: outerStop,
    opacity: opacity,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoChoices<EcSimAlignment>(
      label: 'Center',
      value: center,
      options: _kAlignChoices,
      labelOf: _alignLabel,
      onChanged: (v) {
        center = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Radius',
      value: radius,
      min: 0.4,
      max: 2.0,
      step: 0.05,
      onChanged: (v) {
        radius = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Inner Stop',
      value: innerStop,
      min: 0.0,
      max: outerStop,
      step: 0.05,
      onChanged: (v) {
        innerStop = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if (center != EcSimAlignment.center) 'center': fmtAlignment(center),
    if ((radius - EcSimVignetteDefaults.radius).abs() > 0.02)
      'radius': radius.toStringAsFixed(2),
    if ((innerStop - EcSimVignetteDefaults.innerStop).abs() > 0.02)
      'innerStop': innerStop.toStringAsFixed(2),
  });

  @override
  void reset() {
    super.reset();
    center = EcSimAlignment.center;
    radius = EcSimVignetteDefaults.radius;
    innerStop = EcSimVignetteDefaults.innerStop;
    outerStop = EcSimVignetteDefaults.outerStop;
  }
}
