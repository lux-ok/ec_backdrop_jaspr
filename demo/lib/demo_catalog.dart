// demo_catalog.dart

import 'package:ec_backdrop_jaspr/ec_backdrop_jaspr.dart';

import 'demo_model.dart';
import 'models_part1.dart';
import 'models_part2.dart';

/// Ordered catalog of all 28 backdrop demos (25 animated, 3 static).
final List<EcDemoDescriptor> kEcBackdropDemos = [
  EcDemoDescriptor(
    name: 'Aurora',
    factoryName: 'aurora',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcAuroraDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Birds',
    factoryName: 'birds',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcBirdsDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Bokeh',
    factoryName: 'bokeh',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcBokehDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Caustics',
    factoryName: 'caustics',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcCausticsDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'DNA Helix',
    factoryName: 'dnaHelix',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcDnaHelixDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Fireflies',
    factoryName: 'fireflies',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcFirefliesDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Flow Field',
    factoryName: 'flowField',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcFlowFieldDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Game of Life',
    factoryName: 'gameOfLife',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcGameOfLifeDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Halftone',
    factoryName: 'halftone',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcHalftoneDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Lightning',
    factoryName: 'lightning',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcLightningDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Lissajous',
    factoryName: 'lissajous',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcLissajousDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Low Poly',
    factoryName: 'lowPoly',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcLowPolyDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Matrix Rain',
    factoryName: 'matrixRain',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcMatrixRainDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Metaballs',
    factoryName: 'metaballs',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcMetaballsDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Petals',
    factoryName: 'petals',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcPetalsDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Plexus',
    factoryName: 'plexus',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcPlexusDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Radar',
    factoryName: 'radar',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcRadarDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Rain',
    factoryName: 'rain',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcRainDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Ripple',
    factoryName: 'ripple',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcRippleDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Snow',
    factoryName: 'snow',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcSnowDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Starfield',
    factoryName: 'starfield',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcStarfieldDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Topographic',
    factoryName: 'topographic',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcTopographicDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'TV Noise',
    factoryName: 'tvNoise',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcTvNoiseDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Warp',
    factoryName: 'warp',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcWarpDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Wave',
    factoryName: 'wave',
    isStatic: false,
    createModel: ({EcBackdropController? controller}) =>
        EcWaveDemoModel(controller: controller),
  ),
  EcDemoDescriptor(
    name: 'Blur',
    factoryName: 'blur',
    isStatic: true,
    createModel: ({EcBackdropController? controller}) => EcBlurDemoModel(),
  ),
  EcDemoDescriptor(
    name: 'Grid',
    factoryName: 'grid',
    isStatic: true,
    createModel: ({EcBackdropController? controller}) => EcGridDemoModel(),
  ),
  EcDemoDescriptor(
    name: 'Vignette',
    factoryName: 'vignette',
    isStatic: true,
    createModel: ({EcBackdropController? controller}) => EcVignetteDemoModel(),
  ),
];
