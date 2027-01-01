// models_part1.dart

import 'package:ec_backdrop_jaspr/ec_backdrop_jaspr.dart';
import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'demo_controls.dart';
import 'demo_model.dart';

Color _argb(int v) => Color.rgba(
  (v >> 16) & 0xFF,
  (v >> 8) & 0xFF,
  v & 0xFF,
  ((v >> 24) & 0xFF) / 255.0,
);

const List<EcColorPreset> _kAuroraPalettes = [
  EcColorPreset('Aurora', [
    Color.rgba(56, 189, 248, 1.0),
    Color.rgba(129, 140, 248, 1.0),
    Color.rgba(192, 132, 252, 1.0),
  ]),
  EcColorPreset('Sunset', [
    Color.rgba(249, 115, 22, 1.0),
    Color.rgba(236, 72, 153, 1.0),
    Color.rgba(250, 204, 21, 1.0),
  ]),
  EcColorPreset('Emerald', [
    Color.rgba(16, 185, 129, 1.0),
    Color.rgba(6, 182, 212, 1.0),
    Color.rgba(59, 130, 246, 1.0),
  ]),
];

class EcAuroraDemoModel extends EcDemoModel {
  EcAuroraDemoModel({super.controller});
  int paletteIdx = 0;
  double speed = EcSimAuroraDefaults.speed;
  double blurSigma = EcSimAuroraDefaults.blurSigma;

  @override
  String get name => 'Aurora';
  @override
  String get factoryName => 'aurora';
  @override
  String get summary => 'Soft drifting radial-gradient mesh glow orbs.';
  @override
  double get defaultOpacity => EcSimAuroraDefaults.opacity;

  @override
  Component buildBackdrop() => EcBackdrop.aurora(
    colors: _kAuroraPalettes[paletteIdx].colors,
    opacity: opacity,
    speed: speed,
    blurSigma: blurSigma,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoPalettePicker(
      label: 'Palette',
      presets: _kAuroraPalettes,
      selectedIndex: paletteIdx,
      onSelected: (v) {
        paletteIdx = v;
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
    demoSlider(
      label: 'Blur Sigma',
      value: blurSigma,
      min: 0.0,
      max: 120.0,
      step: 2.0,
      format: (v) => '${v.round()}px',
      onChanged: (v) {
        blurSigma = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if (paletteIdx != 0)
      'colors': fmtColorList(_kAuroraPalettes[paletteIdx].colors),
    if ((speed - EcSimAuroraDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
    if ((blurSigma - EcSimAuroraDefaults.blurSigma).abs() > 0.5)
      'blurSigma': blurSigma.round().toString(),
  });

  @override
  void reset() {
    super.reset();
    paletteIdx = 0;
    speed = EcSimAuroraDefaults.speed;
    blurSigma = EcSimAuroraDefaults.blurSigma;
  }
}

const List<EcColorPreset> _kBirdsPalettes = [
  EcColorPreset('Sky', [
    Color.rgba(226, 232, 240, 0.85),
    Color.rgba(148, 163, 184, 0.8),
    Color.rgba(56, 189, 248, 0.8),
  ]),
  EcColorPreset('Dusk', [
    Color.rgba(253, 186, 116, 0.88),
    Color.rgba(251, 113, 133, 0.82),
    Color.rgba(196, 181, 253, 0.82),
  ]),
  EcColorPreset('Ink', [
    Color.rgba(15, 23, 42, 0.82),
    Color.rgba(51, 65, 85, 0.78),
    Color.rgba(71, 85, 105, 0.72),
  ]),
];

class EcBirdsDemoModel extends EcDemoModel {
  EcBirdsDemoModel({super.controller});
  int paletteIdx = 0;
  int birdCount = EcSimBirdsDefaults.birdCount;
  EcBirdShape shape = EcBirdShape.swift;
  EcBirdsBoundary boundary = EcSimBirdsDefaults.boundary;
  double birdSize = 14.0;
  double speed = EcSimBirdsDefaults.speed;
  double flapSpeed = EcSimBirdsDefaults.flapSpeed;

  @override
  String get name => 'Birds';
  @override
  String get factoryName => 'birds';
  @override
  String get summary => 'Zero-allocation SoA Boids flocking simulation.';

  @override
  Component buildBackdrop() => EcBackdrop.birds(
    birdCount: birdCount,
    colors: _kBirdsPalettes[paletteIdx].colors,
    shape: shape,
    boundary: boundary,
    birdSize: birdSize,
    speed: speed,
    flapSpeed: flapSpeed,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoPalettePicker(
      label: 'Palette',
      presets: _kBirdsPalettes,
      selectedIndex: paletteIdx,
      onSelected: (v) {
        paletteIdx = v;
        onChanged();
      },
    ),
    demoChoices<EcBirdShape>(
      label: 'Shape',
      value: shape,
      options: EcBirdShape.values,
      labelOf: (o) => o.name,
      onChanged: (v) {
        shape = v;
        onChanged();
      },
    ),
    demoChoices<EcBirdsBoundary>(
      label: 'Boundary',
      value: boundary,
      options: EcBirdsBoundary.values,
      labelOf: (o) => o.name,
      onChanged: (v) {
        boundary = v;
        onChanged();
      },
    ),
    demoIntSlider(
      label: 'Bird Count',
      value: birdCount,
      min: 8,
      max: 140,
      step: 2,
      onChanged: (v) {
        birdCount = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Bird Size',
      value: birdSize,
      min: 6.0,
      max: 24.0,
      step: 1.0,
      format: (v) => '${v.round()}px',
      onChanged: (v) {
        birdSize = v;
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
    demoSlider(
      label: 'Flap Speed',
      value: flapSpeed,
      min: 0.0,
      max: 18.0,
      step: 0.5,
      onChanged: (v) {
        flapSpeed = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if (birdCount != EcSimBirdsDefaults.birdCount) 'birdCount': '$birdCount',
    if (shape != EcSimBirdsDefaults.shape) 'shape': 'EcBirdShape.${shape.name}',
    if (boundary != EcSimBirdsDefaults.boundary)
      'boundary': 'EcBirdsBoundary.${boundary.name}',
    if ((birdSize - EcSimBirdsDefaults.birdSize).abs() > 0.5)
      'birdSize': birdSize.toStringAsFixed(0),
    if ((speed - EcSimBirdsDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
    if ((flapSpeed - EcSimBirdsDefaults.flapSpeed).abs() > 0.1)
      'flapSpeed': flapSpeed.toStringAsFixed(1),
    if (paletteIdx != 0)
      'colors': fmtColorList(_kBirdsPalettes[paletteIdx].colors),
  });

  @override
  void reset() {
    super.reset();
    paletteIdx = 0;
    birdCount = EcSimBirdsDefaults.birdCount;
    shape = EcBirdShape.swift;
    boundary = EcSimBirdsDefaults.boundary;
    birdSize = 14.0;
    speed = EcSimBirdsDefaults.speed;
    flapSpeed = EcSimBirdsDefaults.flapSpeed;
  }
}

const List<EcColorPreset> _kBokehPalettes = [
  EcColorPreset('Cool', [
    Color.rgba(56, 189, 248, 0.2),
    Color.rgba(129, 140, 248, 0.2),
    Color.rgba(244, 114, 182, 0.18),
    Color.rgba(251, 191, 36, 0.16),
  ]),
  EcColorPreset('Warm', [
    Color.rgba(251, 191, 36, 0.24),
    Color.rgba(251, 113, 133, 0.22),
    Color.rgba(249, 115, 22, 0.22),
  ]),
];

class EcBokehDemoModel extends EcDemoModel {
  EcBokehDemoModel({super.controller});
  int paletteIdx = 0;
  int count = EcSimBokehDefaults.count;
  EcBokehShape shape = EcSimBokehDefaults.shape;
  double speed = EcSimBokehDefaults.speed;
  double maxRadius = EcSimBokehDefaults.maxRadius;

  @override
  String get name => 'Bokeh';
  @override
  String get factoryName => 'bokeh';
  @override
  String get summary => 'Shallow depth-of-field soft-rim lens bokeh discs.';

  @override
  Component buildBackdrop() => EcBackdrop.bokeh(
    count: count,
    colors: _kBokehPalettes[paletteIdx].colors,
    shape: shape,
    maxRadius: maxRadius,
    speed: speed,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoPalettePicker(
      label: 'Palette',
      presets: _kBokehPalettes,
      selectedIndex: paletteIdx,
      onSelected: (v) {
        paletteIdx = v;
        onChanged();
      },
    ),
    demoChoices<EcBokehShape>(
      label: 'Shape',
      value: shape,
      options: EcBokehShape.values,
      labelOf: (o) => o.name,
      onChanged: (v) {
        shape = v;
        onChanged();
      },
    ),
    demoIntSlider(
      label: 'Count',
      value: count,
      min: 6,
      max: 60,
      onChanged: (v) {
        count = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Max Radius',
      value: maxRadius,
      min: 24.0,
      max: 110.0,
      step: 2.0,
      format: (v) => '${v.round()}px',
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
    if (count != EcSimBokehDefaults.count) 'count': '$count',
    if (shape != EcSimBokehDefaults.shape)
      'shape': 'EcBokehShape.${shape.name}',
    if ((maxRadius - EcSimBokehDefaults.maxRadius).abs() > 0.5)
      'maxRadius': maxRadius.round().toString(),
    if ((speed - EcSimBokehDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
    if (paletteIdx != 0)
      'colors': fmtColorList(_kBokehPalettes[paletteIdx].colors),
  });

  @override
  void reset() {
    super.reset();
    paletteIdx = 0;
    count = EcSimBokehDefaults.count;
    shape = EcSimBokehDefaults.shape;
    speed = EcSimBokehDefaults.speed;
    maxRadius = EcSimBokehDefaults.maxRadius;
  }
}

const List<EcSingleColorPreset> _kCausticsColors = [
  EcSingleColorPreset('Cyan', Color.rgba(56, 189, 248, 0.7)),
  EcSingleColorPreset('Teal', Color.rgba(20, 184, 166, 0.75)),
  EcSingleColorPreset('Indigo', Color.rgba(129, 140, 248, 0.75)),
];

class EcCausticsDemoModel extends EcDemoModel {
  EcCausticsDemoModel({super.controller});
  int colorIdx = 0;
  int cellCount = EcSimCausticsDefaults.cellCount;
  double resolution = 24.0;
  double speed = EcSimCausticsDefaults.speed;
  double intensity = EcSimCausticsDefaults.intensity;

  @override
  String get name => 'Caustics';
  @override
  String get factoryName => 'caustics';
  @override
  String get summary => 'Shimmering underwater Voronoi light-web mesh.';

  @override
  Component buildBackdrop() => EcBackdrop.caustics(
    cellCount: cellCount,
    color: _kCausticsColors[colorIdx].color,
    resolution: resolution,
    speed: speed,
    intensity: intensity,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoColorPicker(
      label: 'Tint',
      presets: _kCausticsColors,
      selectedIndex: colorIdx,
      onSelected: (v) {
        colorIdx = v;
        onChanged();
      },
    ),
    demoIntSlider(
      label: 'Cells',
      value: cellCount,
      min: 6,
      max: 40,
      onChanged: (v) {
        cellCount = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Resolution',
      value: resolution,
      min: 12.0,
      max: 48.0,
      step: 2.0,
      format: (v) => '${v.round()}px',
      onChanged: (v) {
        resolution = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Intensity',
      value: intensity,
      min: 0.4,
      max: 2.0,
      onChanged: (v) {
        intensity = v;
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
    if (cellCount != EcSimCausticsDefaults.cellCount) 'cellCount': '$cellCount',
    if (colorIdx != 0) 'color': fmtColor(_kCausticsColors[colorIdx].color),
    if ((resolution - EcSimCausticsDefaults.resolution).abs() > 0.5)
      'resolution': resolution.round().toString(),
    if ((intensity - EcSimCausticsDefaults.intensity).abs() > 0.02)
      'intensity': intensity.toStringAsFixed(2),
    if ((speed - EcSimCausticsDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
  });

  @override
  void reset() {
    super.reset();
    colorIdx = 0;
    cellCount = EcSimCausticsDefaults.cellCount;
    resolution = 24.0;
    speed = EcSimCausticsDefaults.speed;
    intensity = EcSimCausticsDefaults.intensity;
  }
}

class EcDnaHelixDemoModel extends EcDemoModel {
  EcDnaHelixDemoModel({super.controller});
  EcSimAxis axis = EcSimAxis.vertical;
  int pairCount = EcSimDnaHelixDefaults.pairCount;
  double turns = EcSimDnaHelixDefaults.turns;
  double speed = EcSimDnaHelixDefaults.speed;

  @override
  String get name => 'DNA Helix';
  @override
  String get factoryName => 'dnaHelix';
  @override
  String get summary => '3D projected rotating double-helix particle strands.';

  @override
  Component buildBackdrop() => EcBackdrop.dnaHelix(
    axis: axis,
    pairCount: pairCount,
    turns: turns,
    speed: speed,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoChoices<EcSimAxis>(
      label: 'Axis',
      value: axis,
      options: EcSimAxis.values,
      labelOf: (o) => o.name,
      onChanged: (v) {
        axis = v;
        onChanged();
      },
    ),
    demoIntSlider(
      label: 'Pairs',
      value: pairCount,
      min: 8,
      max: 48,
      onChanged: (v) {
        pairCount = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Turns',
      value: turns,
      min: 0.5,
      max: 5.0,
      step: 0.1,
      onChanged: (v) {
        turns = v;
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
    if (axis != EcSimAxis.vertical) 'axis': 'EcSimAxis.${axis.name}',
    if (pairCount != EcSimDnaHelixDefaults.pairCount) 'pairCount': '$pairCount',
    if ((turns - EcSimDnaHelixDefaults.turns).abs() > 0.05)
      'turns': turns.toStringAsFixed(1),
    if ((speed - EcSimDnaHelixDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
  });

  @override
  void reset() {
    super.reset();
    axis = EcSimAxis.vertical;
    pairCount = EcSimDnaHelixDefaults.pairCount;
    turns = EcSimDnaHelixDefaults.turns;
    speed = EcSimDnaHelixDefaults.speed;
  }
}

class EcFirefliesDemoModel extends EcDemoModel {
  EcFirefliesDemoModel({super.controller});
  int count = EcSimFirefliesDefaults.count;
  double speed = EcSimFirefliesDefaults.speed;
  double pulseSpeed = EcSimFirefliesDefaults.pulseSpeed;
  double glowScale = EcSimFirefliesDefaults.glowScale;

  @override
  String get name => 'Fireflies';
  @override
  String get factoryName => 'fireflies';
  @override
  String get summary => 'Bioluminescent Brownian drift with breathing halos.';

  @override
  Component buildBackdrop() => EcBackdrop.fireflies(
    count: count,
    speed: speed,
    pulseSpeed: pulseSpeed,
    glowScale: glowScale,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoIntSlider(
      label: 'Count',
      value: count,
      min: 10,
      max: 90,
      onChanged: (v) {
        count = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Glow Scale',
      value: glowScale,
      min: 1.5,
      max: 8.0,
      step: 0.25,
      onChanged: (v) {
        glowScale = v;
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
    demoSlider(
      label: 'Pulse Speed',
      value: pulseSpeed,
      min: 0.0,
      max: 4.0,
      step: 0.1,
      onChanged: (v) {
        pulseSpeed = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if (count != EcSimFirefliesDefaults.count) 'count': '$count',
    if ((glowScale - EcSimFirefliesDefaults.glowScale).abs() > 0.05)
      'glowScale': glowScale.toStringAsFixed(2),
    if ((speed - EcSimFirefliesDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
    if ((pulseSpeed - EcSimFirefliesDefaults.pulseSpeed).abs() > 0.05)
      'pulseSpeed': pulseSpeed.toStringAsFixed(1),
  });

  @override
  void reset() {
    super.reset();
    count = EcSimFirefliesDefaults.count;
    speed = EcSimFirefliesDefaults.speed;
    pulseSpeed = EcSimFirefliesDefaults.pulseSpeed;
    glowScale = EcSimFirefliesDefaults.glowScale;
  }
}

class EcFlowFieldDemoModel extends EcDemoModel {
  EcFlowFieldDemoModel({super.controller});
  int particleCount = EcSimFlowFieldDefaults.particleCount;
  int trailLength = EcSimFlowFieldDefaults.trailLength;
  double strokeWidth = EcSimFlowFieldDefaults.strokeWidth;
  double speed = EcSimFlowFieldDefaults.speed;

  @override
  String get name => 'Flow Field';
  @override
  String get factoryName => 'flowField';
  @override
  String get summary => 'Silk-ribbon particles steered by a 2D noise field.';

  @override
  Component buildBackdrop() => EcBackdrop.flowField(
    particleCount: particleCount,
    trailLength: trailLength,
    strokeWidth: strokeWidth,
    speed: speed,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoIntSlider(
      label: 'Particles',
      value: particleCount,
      min: 20,
      max: 180,
      step: 5,
      onChanged: (v) {
        particleCount = v;
        onChanged();
      },
    ),
    demoIntSlider(
      label: 'Trail Length',
      value: trailLength,
      min: 4,
      max: 28,
      onChanged: (v) {
        trailLength = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Stroke Width',
      value: strokeWidth,
      min: 0.6,
      max: 4.0,
      step: 0.2,
      onChanged: (v) {
        strokeWidth = v;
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
    if (particleCount != EcSimFlowFieldDefaults.particleCount)
      'particleCount': '$particleCount',
    if (trailLength != EcSimFlowFieldDefaults.trailLength)
      'trailLength': '$trailLength',
    if ((strokeWidth - EcSimFlowFieldDefaults.strokeWidth).abs() > 0.05)
      'strokeWidth': strokeWidth.toStringAsFixed(1),
    if ((speed - EcSimFlowFieldDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
  });

  @override
  void reset() {
    super.reset();
    particleCount = EcSimFlowFieldDefaults.particleCount;
    trailLength = EcSimFlowFieldDefaults.trailLength;
    strokeWidth = EcSimFlowFieldDefaults.strokeWidth;
    speed = EcSimFlowFieldDefaults.speed;
  }
}

class EcGameOfLifeDemoModel extends EcDemoModel {
  EcGameOfLifeDemoModel({super.controller});
  double cellSize = EcSimGameOfLifeDefaults.cellSize;
  double stepRate = EcSimGameOfLifeDefaults.stepRate;
  double density = EcSimGameOfLifeDefaults.density;
  bool autoReseed = EcSimGameOfLifeDefaults.autoReseed;

  @override
  String get name => 'Game of Life';
  @override
  String get factoryName => 'gameOfLife';
  @override
  String get summary => 'Conway cellular automaton with smooth fade trails.';

  @override
  Component buildBackdrop() => EcBackdrop.gameOfLife(
    cellSize: cellSize,
    stepRate: stepRate,
    density: density,
    autoReseed: autoReseed,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoSlider(
      label: 'Cell Size',
      value: cellSize,
      min: 8.0,
      max: 28.0,
      step: 1.0,
      format: (v) => '${v.round()}px',
      onChanged: (v) {
        cellSize = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Step Rate',
      value: stepRate,
      min: 0.0,
      max: 18.0,
      step: 0.5,
      format: (v) => '${v.toStringAsFixed(1)}/s',
      onChanged: (v) {
        stepRate = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Initial Density',
      value: density,
      min: 0.08,
      max: 0.55,
      step: 0.02,
      onChanged: (v) {
        density = v;
        onChanged();
      },
    ),
    demoToggle(
      label: 'Auto Reseed',
      value: autoReseed,
      onChanged: (v) {
        autoReseed = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if ((cellSize - EcSimGameOfLifeDefaults.cellSize).abs() > 0.5)
      'cellSize': cellSize.round().toString(),
    if ((stepRate - EcSimGameOfLifeDefaults.stepRate).abs() > 0.1)
      'stepRate': stepRate.toStringAsFixed(1),
    if ((density - EcSimGameOfLifeDefaults.density).abs() > 0.01)
      'density': density.toStringAsFixed(2),
    if (autoReseed != EcSimGameOfLifeDefaults.autoReseed)
      'autoReseed': '$autoReseed',
  });

  @override
  void reset() {
    super.reset();
    cellSize = EcSimGameOfLifeDefaults.cellSize;
    stepRate = EcSimGameOfLifeDefaults.stepRate;
    density = EcSimGameOfLifeDefaults.density;
    autoReseed = EcSimGameOfLifeDefaults.autoReseed;
  }
}

class EcHalftoneDemoModel extends EcDemoModel {
  EcHalftoneDemoModel({super.controller});
  double spacing = EcSimHalftoneDefaults.spacing;
  double maxRadius = EcSimHalftoneDefaults.maxRadius;
  double speed = EcSimHalftoneDefaults.speed;
  double frequency = EcSimHalftoneDefaults.frequency;

  @override
  String get name => 'Halftone';
  @override
  String get factoryName => 'halftone';
  @override
  String get summary => '2D interference wave pulsing dot matrix.';

  @override
  Component buildBackdrop() => EcBackdrop.halftone(
    spacing: spacing,
    maxRadius: maxRadius,
    speed: speed,
    frequency: frequency,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoSlider(
      label: 'Spacing',
      value: spacing,
      min: 10.0,
      max: 36.0,
      step: 1.0,
      format: (v) => '${v.round()}px',
      onChanged: (v) {
        spacing = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Max Radius',
      value: maxRadius,
      min: 2.0,
      max: 14.0,
      step: 0.5,
      format: (v) => '${v.toStringAsFixed(1)}px',
      onChanged: (v) {
        maxRadius = v;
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
    if ((spacing - EcSimHalftoneDefaults.spacing).abs() > 0.5)
      'spacing': spacing.round().toString(),
    if ((maxRadius - EcSimHalftoneDefaults.maxRadius).abs() > 0.1)
      'maxRadius': maxRadius.toStringAsFixed(1),
    if ((speed - EcSimHalftoneDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
  });

  @override
  void reset() {
    super.reset();
    spacing = EcSimHalftoneDefaults.spacing;
    maxRadius = EcSimHalftoneDefaults.maxRadius;
    speed = EcSimHalftoneDefaults.speed;
    frequency = EcSimHalftoneDefaults.frequency;
  }
}

class EcLightningDemoModel extends EcDemoModel {
  EcLightningDemoModel({super.controller});
  int boltCount = EcSimLightningDefaults.boltCount;
  double frequency = EcSimLightningDefaults.frequency;
  double strokeWidth = EcSimLightningDefaults.strokeWidth;
  double speed = EcSimLightningDefaults.speed;

  @override
  String get name => 'Lightning';
  @override
  String get factoryName => 'lightning';
  @override
  String get summary => 'Midpoint-displacement fractal plasma arcs.';

  @override
  Component buildBackdrop() => EcBackdrop.lightning(
    boltCount: boltCount,
    frequency: frequency,
    strokeWidth: strokeWidth,
    speed: speed,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoIntSlider(
      label: 'Bolts',
      value: boltCount,
      min: 1,
      max: 6,
      onChanged: (v) {
        boltCount = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Frequency',
      value: frequency,
      min: 0.2,
      max: 2.5,
      step: 0.05,
      onChanged: (v) {
        frequency = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Stroke Width',
      value: strokeWidth,
      min: 1.0,
      max: 4.0,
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
      max: 2.5,
      onChanged: (v) {
        speed = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if (boltCount != EcSimLightningDefaults.boltCount)
      'boltCount': '$boltCount',
    if ((frequency - EcSimLightningDefaults.frequency).abs() > 0.02)
      'frequency': frequency.toStringAsFixed(2),
    if ((strokeWidth - EcSimLightningDefaults.strokeWidth).abs() > 0.05)
      'strokeWidth': strokeWidth.toStringAsFixed(2),
    if ((speed - EcSimLightningDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
  });

  @override
  void reset() {
    super.reset();
    boltCount = EcSimLightningDefaults.boltCount;
    frequency = EcSimLightningDefaults.frequency;
    strokeWidth = EcSimLightningDefaults.strokeWidth;
    speed = EcSimLightningDefaults.speed;
  }
}

class EcLissajousDemoModel extends EcDemoModel {
  EcLissajousDemoModel({super.controller});
  int ribbonCount = EcSimLissajousDefaults.ribbonCount;
  double freqX = EcSimLissajousDefaults.freqX;
  double freqY = EcSimLissajousDefaults.freqY;
  double speed = EcSimLissajousDefaults.speed;

  @override
  String get name => 'Lissajous';
  @override
  String get factoryName => 'lissajous';
  @override
  String get summary => 'Analytical harmonic silk-ribbon curves.';

  @override
  Component buildBackdrop() => EcBackdrop.lissajous(
    ribbonCount: ribbonCount,
    freqX: freqX,
    freqY: freqY,
    speed: speed,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoIntSlider(
      label: 'Ribbons',
      value: ribbonCount,
      min: 1,
      max: 10,
      onChanged: (v) {
        ribbonCount = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Freq X',
      value: freqX,
      min: 1.0,
      max: 7.0,
      step: 0.5,
      onChanged: (v) {
        freqX = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Freq Y',
      value: freqY,
      min: 1.0,
      max: 7.0,
      step: 0.5,
      onChanged: (v) {
        freqY = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Speed',
      value: speed,
      min: 0.0,
      max: 2.0,
      onChanged: (v) {
        speed = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if (ribbonCount != EcSimLissajousDefaults.ribbonCount)
      'ribbonCount': '$ribbonCount',
    if ((freqX - EcSimLissajousDefaults.freqX).abs() > 0.05)
      'freqX': freqX.toStringAsFixed(1),
    if ((freqY - EcSimLissajousDefaults.freqY).abs() > 0.05)
      'freqY': freqY.toStringAsFixed(1),
    if ((speed - EcSimLissajousDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
  });

  @override
  void reset() {
    super.reset();
    ribbonCount = EcSimLissajousDefaults.ribbonCount;
    freqX = EcSimLissajousDefaults.freqX;
    freqY = EcSimLissajousDefaults.freqY;
    speed = EcSimLissajousDefaults.speed;
  }
}

const List<EcColorPreset> _kLowPolyPalettes = [
  EcColorPreset('Abyss', [
    Color.rgba(15, 23, 42, 1.0),
    Color.rgba(30, 58, 138, 1.0),
    Color.rgba(2, 132, 199, 1.0),
  ]),
  EcColorPreset('Violet', [
    Color.rgba(30, 27, 75, 1.0),
    Color.rgba(88, 28, 135, 1.0),
    Color.rgba(236, 72, 153, 1.0),
  ]),
  EcColorPreset('Forest', [
    Color.rgba(6, 78, 59, 1.0),
    Color.rgba(13, 148, 136, 1.0),
    Color.rgba(56, 189, 248, 1.0),
  ]),
];

class EcLowPolyDemoModel extends EcDemoModel {
  EcLowPolyDemoModel({super.controller});
  int paletteIdx = 0;
  double cellSize = EcSimLowPolyDefaults.cellSize;
  double jitter = EcSimLowPolyDefaults.jitter;
  double lightIntensity = EcSimLowPolyDefaults.lightIntensity;
  double speed = EcSimLowPolyDefaults.speed;

  @override
  String get name => 'Low Poly';
  @override
  String get factoryName => 'lowPoly';
  @override
  String get summary => 'Animated faceted triangular mesh with shading.';

  @override
  Component buildBackdrop() => EcBackdrop.lowPoly(
    colors: _kLowPolyPalettes[paletteIdx].colors,
    cellSize: cellSize,
    jitter: jitter,
    lightIntensity: lightIntensity,
    speed: speed,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoPalettePicker(
      label: 'Palette',
      presets: _kLowPolyPalettes,
      selectedIndex: paletteIdx,
      onSelected: (v) {
        paletteIdx = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Cell Size',
      value: cellSize,
      min: 36.0,
      max: 140.0,
      step: 4.0,
      format: (v) => '${v.round()}px',
      onChanged: (v) {
        cellSize = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Jitter',
      value: jitter,
      min: 0.0,
      max: 0.46,
      step: 0.02,
      onChanged: (v) {
        jitter = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Lighting',
      value: lightIntensity,
      min: 0.0,
      max: 0.48,
      step: 0.02,
      onChanged: (v) {
        lightIntensity = v;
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
    if (paletteIdx != 0)
      'colors': fmtColorList(_kLowPolyPalettes[paletteIdx].colors),
    if ((cellSize - EcSimLowPolyDefaults.cellSize).abs() > 1.0)
      'cellSize': cellSize.round().toString(),
    if ((jitter - EcSimLowPolyDefaults.jitter).abs() > 0.01)
      'jitter': jitter.toStringAsFixed(2),
    if ((lightIntensity - EcSimLowPolyDefaults.lightIntensity).abs() > 0.01)
      'lightIntensity': lightIntensity.toStringAsFixed(2),
    if ((speed - EcSimLowPolyDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
  });

  @override
  void reset() {
    super.reset();
    paletteIdx = 0;
    cellSize = EcSimLowPolyDefaults.cellSize;
    jitter = EcSimLowPolyDefaults.jitter;
    lightIntensity = EcSimLowPolyDefaults.lightIntensity;
    speed = EcSimLowPolyDefaults.speed;
  }
}

final List<EcSingleColorPreset> _kMatrixColors = [
  EcSingleColorPreset('Emerald', _argb(EcSimMatrixRainDefaults.color)),
  const EcSingleColorPreset('Cyan', Color.rgba(34, 211, 238, 1.0)),
  const EcSingleColorPreset('Amber', Color.rgba(251, 191, 36, 1.0)),
];

class EcMatrixRainDemoModel extends EcDemoModel {
  EcMatrixRainDemoModel({super.controller});
  int colorIdx = 0;
  int columnCount = EcSimMatrixRainDefaults.columnCount;
  double strokeWidth = EcSimMatrixRainDefaults.strokeWidth;
  double speed = EcSimMatrixRainDefaults.speed;

  @override
  String get name => 'Matrix Rain';
  @override
  String get factoryName => 'matrixRain';
  @override
  String get summary => 'Glowing vertical digital rain streaks and heads.';
  @override
  double get defaultOpacity => EcSimMatrixRainDefaults.opacity;

  @override
  Component buildBackdrop() => EcBackdrop.matrixRain(
    color: _kMatrixColors[colorIdx].color,
    opacity: opacity,
    columnCount: columnCount,
    strokeWidth: strokeWidth,
    speed: speed,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoColorPicker(
      label: 'Color',
      presets: _kMatrixColors,
      selectedIndex: colorIdx,
      onSelected: (v) {
        colorIdx = v;
        onChanged();
      },
    ),
    demoIntSlider(
      label: 'Columns',
      value: columnCount,
      min: 10,
      max: 80,
      onChanged: (v) {
        columnCount = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Stroke Width',
      value: strokeWidth,
      min: 1.0,
      max: 5.0,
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
      max: 3.0,
      onChanged: (v) {
        speed = v;
        onChanged();
      },
    ),
  ];

  @override
  String buildCode() => formatCall({
    if (colorIdx != 0) 'color': fmtColor(_kMatrixColors[colorIdx].color),
    if (columnCount != EcSimMatrixRainDefaults.columnCount)
      'columnCount': '$columnCount',
    if ((strokeWidth - EcSimMatrixRainDefaults.strokeWidth).abs() > 0.05)
      'strokeWidth': strokeWidth.toStringAsFixed(2),
    if ((speed - EcSimMatrixRainDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
  });

  @override
  void reset() {
    super.reset();
    colorIdx = 0;
    columnCount = EcSimMatrixRainDefaults.columnCount;
    strokeWidth = EcSimMatrixRainDefaults.strokeWidth;
    speed = EcSimMatrixRainDefaults.speed;
  }
}

class EcMetaballsDemoModel extends EcDemoModel {
  EcMetaballsDemoModel({super.controller});
  int ballCount = EcSimMetaballsDefaults.ballCount;
  bool filled = EcSimMetaballsDefaults.filled;
  double threshold = EcSimMetaballsDefaults.threshold;
  double resolution = 12.0;
  double speed = EcSimMetaballsDefaults.speed;

  @override
  String get name => 'Metaballs';
  @override
  String get factoryName => 'metaballs';
  @override
  String get summary => 'Liquid-glass Marching Squares iso-surface blobs.';

  @override
  Component buildBackdrop() => EcBackdrop.metaballs(
    ballCount: ballCount,
    filled: filled,
    threshold: threshold,
    resolution: resolution,
    speed: speed,
    opacity: opacity,
    controller: controller,
  );

  @override
  List<Component> buildControls(VoidCallback onChanged) => [
    demoToggle(
      label: 'Filled',
      value: filled,
      onChanged: (v) {
        filled = v;
        onChanged();
      },
    ),
    demoIntSlider(
      label: 'Blobs',
      value: ballCount,
      min: 3,
      max: 14,
      onChanged: (v) {
        ballCount = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Threshold',
      value: threshold,
      min: 0.6,
      max: 1.8,
      step: 0.05,
      onChanged: (v) {
        threshold = v;
        onChanged();
      },
    ),
    demoSlider(
      label: 'Resolution',
      value: resolution,
      min: 8.0,
      max: 24.0,
      step: 1.0,
      format: (v) => '${v.round()}px',
      onChanged: (v) {
        resolution = v;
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
    if (ballCount != EcSimMetaballsDefaults.ballCount)
      'ballCount': '$ballCount',
    if (filled != EcSimMetaballsDefaults.filled) 'filled': '$filled',
    if ((threshold - EcSimMetaballsDefaults.threshold).abs() > 0.02)
      'threshold': threshold.toStringAsFixed(2),
    if ((resolution - EcSimMetaballsDefaults.resolution).abs() > 0.5)
      'resolution': resolution.round().toString(),
    if ((speed - EcSimMetaballsDefaults.speed).abs() > 0.01)
      'speed': speed.toStringAsFixed(2),
  });

  @override
  void reset() {
    super.reset();
    ballCount = EcSimMetaballsDefaults.ballCount;
    filled = EcSimMetaballsDefaults.filled;
    threshold = EcSimMetaballsDefaults.threshold;
    resolution = 12.0;
    speed = EcSimMetaballsDefaults.speed;
  }
}
