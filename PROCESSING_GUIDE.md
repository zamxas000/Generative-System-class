# Palm Mystic Light - Processing Version

This project has been converted from a web-based Canvas/JavaScript implementation to a native Processing (Java) sketch.

## What is Processing?

Processing is an open-source platform for visual arts and interactive design. It's perfect for generative art, data visualization, and interactive sketches. You can download it from: https://processing.org/

## How to Use

1. **Download and Install Processing**: Go to https://processing.org/download and install the appropriate version for your operating system.

2. **Open the Sketch**: 
   - Launch the Processing IDE
   - Open the file `sketch.pde` from this folder
   - Or create a new sketch and copy the code from `sketch.pde`

3. **Run the Sketch**:
   - Click the Play button (or press Ctrl+R / Cmd+R)
   - The sketch will open in a new window and start running

## Interactive Features

- **Mouse Click**: Click anywhere on the canvas to create a mystical light
- **Mouse Drag**: Drag your mouse to create water disturbances
- **ESC Key**: Press ESC to exit the sketch

## Features Included

### Water Simulation
A 2D wave propagation simulation that creates realistic water ripples and disturbances.

### Seaweed
Fixed anchor points with swaying green luminous lines that respond to water disturbances.

### Ribbons
Many thin white swaying lines that float throughout the water and respond to nearby lights.

### Meditative Tapeworms
Slow-moving glowing light beings that float gracefully through the water with ethereal movement patterns.

### Lights
Fluorescent glowing orbs that:
- Spawn on mouse click
- Fade out over 60 seconds
- Avoid collisions with each other
- Wander in meditative patterns
- Influence nearby visual elements

## Customization

You can easily modify various parameters in the code:

- **Water cell size**: Change `cellSize` in the WaterSimulation class
- **Seaweed count**: Modify the loop count in `setup()`
- **Ribbon opacity**: Change `alpha` in the Ribbon class
- **Tapeworm speed**: Adjust `speed` values in the TapeWorm class
- **Light lifetime**: Change `lifetime` in the Light class
- **Canvas size**: Modify `size()` in the `settings()` function

## Performance Tips

- Reduce the number of seaweed, ribbons, or tapeworms if the sketch runs slowly
- Lower the canvas resolution in the `settings()` function
- Simplify the water simulation grid by increasing `cellSize`

## System Requirements

- Java Runtime Environment (JRE) 8 or later
- 4GB RAM minimum
- Any modern CPU
- Monitor with at least 1280x720 resolution (can be changed)

## Original Web Version

The original web-based version (HTML/JavaScript/Canvas) is still available in:
- `index.html` - HTML structure
- `app.js` - JavaScript implementation

## Notes

Processing uses a simpler drawing paradigm than web Canvas:
- Colors are handled with RGB/HSB color modes
- No explicit image buffers (uses PGraphics)
- Built-in support for mouse/keyboard input
- Easier integration with hardware (cameras, sensors, etc.)

The water simulation in this Processing version is a simplified version of the original web implementation. For more accurate fluid dynamics, consider using Perlin noise or implementing a more sophisticated algorithm.

## License

This project is open source and available for educational and creative use.

---

Enjoy creating meditative, interactive art with Processing!
