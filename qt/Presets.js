.pragma library

var milky = {
    mode: 1, substrateDensity: 1, indexOfRefraction: 1.45, refractionStrength: .86,
    internalScattering: .48, opticalDepth: 1, spectralIntensity: .84, mineralScale: 62,
    mineralComplexity: .78, internalParallax: .80, surfaceReflectivity: .80,
    edgeThickness: 18, edgeHighlightIntensity: .88,
    grainSize: 1, grainSizeRandomness: 0, iridescence: .35, inclusions: 0
};

var entries = [
    { name: "Milky Opal", values: milky },
    { name: "Black Opal", values: Object.assign({}, milky, { mode: 2 }) },
    { name: "GPT Special", values: Object.assign({}, milky, {
        mode: 2, substrateDensity: .88, indexOfRefraction: 1.52, refractionStrength: 1.22,
        internalScattering: .24, opticalDepth: 1.18, spectralIntensity: 1.4, mineralScale: 43,
        mineralComplexity: .94, internalParallax: .93, surfaceReflectivity: .94,
        edgeThickness: 20, edgeHighlightIntensity: 1.12
    }) }
];
