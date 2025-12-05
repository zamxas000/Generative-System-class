// Processing sketch - Palm Mystic Light
// Converted from web-based Canvas/JavaScript implementation
// Features: water simulation, meditative lights, seaweed, ribbons, tapeworms

import java.util.*;

// Global variables
WaterSimulation water;
List<Seaweed> seaweedList;
List<Ribbon> ribbonList;
List<TapeWorm> wormList;
List<Light> lights;

float deltaTime = 0;
int lastTime = 0;

final int PERSIST_MS = 3000; // milliseconds to trigger light

void settings() {
  size(1280, 720);
}

void setup() {
  smooth(2);
  
  // Initialize all systems
  water = new WaterSimulation(width, height);
  seaweedList = new ArrayList<Seaweed>();
  ribbonList = new ArrayList<Ribbon>();
  wormList = new ArrayList<TapeWorm>();
  lights = new ArrayList<Light>();
  
  // Create initial seaweed
  for (int i = 0; i < max(8, round(width / 160.0)); i++) {
    seaweedList.add(new Seaweed(width, height));
  }
  
  // Create initial ribbons
  for (int i = 0; i < max(20, round(width / 60.0)); i++) {
    ribbonList.add(new Ribbon(width, height));
  }
  
  // Create initial tapeworms
  for (int i = 0; i < max(5, round(width / 240.0)); i++) {
    wormList.add(new TapeWorm(width, height));
  }
  
  lastTime = millis();
}

void draw() {
  int currentTime = millis();
  deltaTime = currentTime - lastTime;
  lastTime = currentTime;
  
  background(6, 8, 18);
  
  float dt = deltaTime / 1000.0; // Delta time in seconds
  
  // Update and render water
  water.update();
  water.render(g);
  
  // Update and render tapeworms
  for (TapeWorm worm : wormList) {
    worm.update(dt);
  }
  for (TapeWorm worm : wormList) {
    worm.render(g);
  }
  
  // Update and render seaweed
  for (Seaweed s : seaweedList) {
    s.update(dt);
  }
  for (Seaweed s : seaweedList) {
    s.render(g);
  }
  
  // Update and render ribbons
  for (Ribbon r : ribbonList) {
    r.update(dt);
  }
  for (Ribbon r : ribbonList) {
    r.render(g);
  }
  
  // Update and render lights
  for (int i = lights.size() - 1; i >= 0; i--) {
    Light light = lights.get(i);
    if (!light.alive()) {
      lights.remove(i);
    } else {
      light.update();
      light.render(g);
    }
  }
  
  // Draw status information
  fill(155, 187, 187);
  textSize(12);
  text("Palm Mystic Light - Processing Version", 10, height - 10);
  text("Lights: " + lights.size(), 10, height - 25);
}

void mousePressed() {
  // Add a test light on mouse click
  lights.add(new Light(mouseX, mouseY, random(360)));
  water.disturbAt(mouseX, mouseY, 44, 800);
}

void mouseDragged() {
  // Disturb water on mouse drag
  water.disturbAt(mouseX, mouseY, 28, 240);
}

// ============================================================
// WATER SIMULATION CLASS
// ============================================================
class WaterSimulation {
  int cellSize = 8;
  int gridW, gridH;
  float[] map, mapPrev;
  float damping = 0.99;
  
  WaterSimulation(int w, int h) {
    gridW = max(200, round(w / float(cellSize)));
    gridH = max(120, round(h / float(cellSize)));
    map = new float[gridW * gridH];
    mapPrev = new float[gridW * gridH];
  }
  
  void disturbAt(float px, float py, float radius, float strength) {
    int cx = floor((px / width) * gridW);
    int cy = floor((py / height) * gridH);
    int r = max(1, round(radius / cellSize));
    
    for (int y = max(1, cy - r); y < min(gridH - 1, cy + r); y++) {
      for (int x = max(1, cx - r); x < min(gridW - 1, cx + r); x++) {
        float dx = x - cx;
        float dy = y - cy;
        float d = sqrt(dx * dx + dy * dy);
        if (d <= r) {
          int idx = x + y * gridW;
          mapPrev[idx] += (1 - (d / r)) * strength * (0.4 + random(0.6));
        }
      }
    }
  }
  
  void update() {
    // Wave propagation
    for (int y = 1; y < gridH - 1; y++) {
      int row = y * gridW;
      for (int x = 1; x < gridW - 1; x++) {
        int idx = row + x;
        float sum = mapPrev[idx - 1] + mapPrev[idx + 1] + mapPrev[idx - gridW] + mapPrev[idx + gridW];
        float v = (sum / 2.0) - map[idx];
        v *= damping;
        map[idx] = v;
      }
    }
    
    // Swap buffers
    float[] tmp = mapPrev;
    mapPrev = map;
    map = tmp;
  }
  
  void render(PGraphics pg) {
    pg.loadPixels();
    int[] pixels = pg.pixels;
    
    for (int y = 0; y < gridH; y++) {
      for (int x = 0; x < gridW; x++) {
        int idx = x + y * gridW;
        float v = mapPrev[idx];
        float shade = constrain(v * 0.0009, -1, 1);
        
        float base = 28 + shade * -10;
        base = constrain(base, 6, 220);
        
        float r = constrain(base + 6, 0, 255);
        float g = constrain(base + 12, 0, 255);
        float b = constrain(base + 44, 0, 255);
        float a = min(255, (220 + abs(shade) * 30) * 1.75);
        
        // Scale up to screen resolution
        int sx = round((float)x / gridW * width);
        int sy = round((float)y / gridH * height);
        
        if (sx >= 0 && sx < width && sy >= 0 && sy < height) {
          int pixelIdx = sy * width + sx;
          if (pixelIdx >= 0 && pixelIdx < pixels.length) {
            pixels[pixelIdx] = color(r, g, b, a);
          }
        }
      }
    }
    
    pg.updatePixels();
    
    // Overlay darkening layer
    pg.fill(6, 12, 28, 90);
    pg.rect(0, 0, width, height);
  }
}

// ============================================================
// SEAWEED CLASS
// ============================================================
class Seaweed {
  float anchorX, baseY, len;
  int segs;
  float hue, amp, speed, phase, wiggle;
  
  Seaweed(int w, int h) {
    anchorX = random(w);
    baseY = h * (0.82 + random(0.12));
    len = h * (0.18 + random(0.28));
    segs = 6 + floor(random(7));
    hue = 150 + random(80);
    amp = 6 + random(32);
    speed = 0.2 + random(0.4);
    phase = random(TWO_PI);
    wiggle = 0;
  }
  
  void disturbAt(float px, float py, float strength) {
    float dx = anchorX - px;
    float dy = baseY - py;
    float d = sqrt(dx * dx + dy * dy);
    
    if (d < 180) {
      phase += (random(1) - 0.5) * 1.2 * strength;
      wiggle = min(1.6, wiggle + 0.6 * strength);
    }
  }
  
  void update(float dt) {
    phase += speed * dt * 0.6;
    wiggle *= 0.96;
  }
  
  void render(PGraphics pg) {
    pg.stroke(140, 85, 88);
    pg.strokeWeight(2.2);
    pg.noFill();
    pg.beginShape();
    
    for (int i = 0; i <= segs; i++) {
      float frac = i / float(segs);
      float y = baseY - frac * len;
      float sway = sin(phase + frac * 3.2) * (amp * (0.25 + frac)) * (1 + wiggle);
      float x = anchorX + sway;
      pg.vertex(x, y);
    }
    
    pg.endShape();
  }
}

// ============================================================
// RIBBON CLASS
// ============================================================
class Ribbon {
  float x, y0, len;
  int segs;
  float phase, speed, amp, width, alpha;
  
  Ribbon(int w, int h) {
    x = random(w);
    y0 = h * (0.15 + random(0.7));
    len = 60 + random(280);
    segs = 8 + floor(random(8));
    phase = random(TWO_PI);
    speed = 0.15 + random(0.25);
    amp = 6 + random(24);
    width = 0.8 + random(1.2);
    alpha = 0.06 + random(0.08);
  }
  
  void disturbAt(float px, float py, float strength) {
    float dx = x - px;
    float dy = y0 - py;
    float d = sqrt(dx * dx + dy * dy);
    
    if (d < 140) {
      phase += (random(1) - 0.5) * 1.6 * strength;
      amp = min(40, amp + 6 * strength);
    }
  }
  
  void update(float dt) {
    phase += speed * dt;
    amp *= 0.997;
  }
  
  void render(PGraphics pg) {
    pg.strokeWeight(width);
    pg.stroke(255, 255, 255, alpha * 255);
    pg.noFill();
    pg.beginShape();
    
    for (int i = 0; i <= segs; i++) {
      float f = i / float(segs);
      float y = y0 - f * len;
      float sway = sin(phase + f * 3.0) * (amp * (0.2 + f * 0.9));
      float px = x + sway;
      pg.vertex(px, y);
    }
    
    pg.endShape();
  }
}

// ============================================================
// TAPEWORM CLASS (Meditative light beings)
// ============================================================
class TapeWorm {
  ArrayList<PVector> points;
  float speed, wiggleSpeed, wiggleAmount, thickness;
  float targetX, targetY;
  float age;
  float nextDirectionChange;
  float noisePhase, noiseSpeed;
  
  TapeWorm(int w, int h) {
    points = new ArrayList<PVector>();
    
    float x = random(w);
    float y = random(h);
    
    int segments = 15 + floor(random(8));
    for (int i = 0; i < segments; i++) {
      float angle = (random(0.5) + 0.75) * PI;
      float r = 2 + random(3);
      points.add(new PVector(
        x + cos(angle) * r * i,
        y + sin(angle) * r * i
      ));
    }
    
    speed = 0.15 + random(0.05);
    wiggleSpeed = 0.2 + random(0.1);
    wiggleAmount = 1.5 + random(0.5);
    thickness = 2.5 + random(2);
    targetX = x;
    targetY = y;
    age = 0;
    nextDirectionChange = 3000 + random(4000);
    noisePhase = random(TWO_PI);
    noiseSpeed = 0.1 + random(0.05);
  }
  
  void update(float dt) {
    age += dt * 1000;
    
    noisePhase += noiseSpeed * dt;
    float angleOffset = sin(noisePhase * 0.5) * PI * 0.3;
    
    if (age > nextDirectionChange) {
      float angle = (random(0.7) + 0.65) * PI + angleOffset;
      float distance = 100 + random(200);
      targetX = points.get(0).x + cos(angle) * distance;
      targetY = points.get(0).y + sin(angle) * distance;
      nextDirectionChange = age + 3000 + random(4000);
    }
    
    // Update head
    PVector head = points.get(0);
    float dx = targetX - head.x;
    float dy = targetY - head.y;
    float dist = sqrt(dx * dx + dy * dy);
    
    if (dist > 1) {
      head.x += (dx / dist) * speed * dt * 30;
      head.y += (dy / dist) * speed * dt * 30;
    }
    
    // Damping
    head.x *= pow(0.95, dt * 60);
    head.y *= pow(0.95, dt * 60);
    
    // Keep in bounds
    head.x = constrain(head.x, 20, width - 20);
    head.y = constrain(head.y, 20, height - 20);
    
    // Update body segments
    for (int i = 1; i < points.size(); i++) {
      PVector point = points.get(i);
      PVector prev = points.get(i - 1);
      float spacing = 4;
      
      float phase = noisePhase + i * 0.3;
      float wiggleX = sin(phase) * wiggleAmount * (1 - i / float(points.size()));
      float wiggleY = cos(phase * 0.7) * wiggleAmount * (1 - i / float(points.size()));
      
      float targetPx = prev.x + wiggleX;
      float targetPy = prev.y + wiggleY;
      point.x += (targetPx - point.x) * 0.08;
      point.y += (targetPy - point.y) * 0.08;
      
      float diffX = point.x - prev.x;
      float diffY = point.y - prev.y;
      float diffDist = sqrt(diffX * diffX + diffY * diffY);
      float scale = spacing / diffDist;
      
      point.x = prev.x + diffX * scale;
      point.y = prev.y + diffY * scale;
    }
  }
  
  void render(PGraphics pg) {
    pg.stroke(255, 100);
    pg.strokeWeight(thickness * 2);
    pg.noFill();
    pg.beginShape();
    
    for (PVector p : points) {
      pg.vertex(p.x, p.y);
    }
    
    pg.endShape();
  }
}

// ============================================================
// LIGHT CLASS
// ============================================================
class Light {
  float x, y;
  float hue;
  long created;
  float lifetime = 60000; // 60 seconds
  ArrayList<Particle> particles;
  float vx, vy;
  float baseSpeed, noisePhase, noiseSpeed;
  long lastUpdate;
  
  Light(float x, float y, float hue) {
    this.x = x;
    this.y = y;
    this.hue = hue;
    this.created = millis();
    this.lastUpdate = created;
    this.vx = 0;
    this.vy = 0;
    this.baseSpeed = 8 + random(4);
    this.noisePhase = random(TWO_PI);
    this.noiseSpeed = 0.15 + random(0.1);
    
    particles = new ArrayList<Particle>();
    for (int i = 0; i < 28; i++) {
      float ang = random(TWO_PI);
      float r0 = 6 + random(20);
      float sp = 0.1 + random(1.6);
      particles.add(new Particle(
        cos(ang) * r0,
        sin(ang) * r0,
        cos(ang) * sp,
        sin(ang) * sp * (0.6 + random(0.2)),
        800 + random(600),
        millis()
      ));
    }
  }
  
  boolean alive() {
    return (millis() - created) < lifetime;
  }
  
  void update() {
    long now = millis();
    float dt = (now - lastUpdate) / 1000.0;
    
    noisePhase += noiseSpeed * dt;
    float angle = sin(noisePhase * 0.9) * PI * 1.2 + cos(noisePhase * 0.6) * 0.4;
    float targetVx = cos(angle) * baseSpeed;
    float targetVy = sin(angle) * baseSpeed;
    
    float smoothK = 1 - pow(0.001, dt);
    vx += (targetVx - vx) * smoothK;
    vy += (targetVy - vy) * smoothK;
    
    x += vx * dt;
    y += vy * dt;
    
    // Bounds checking
    x = constrain(x, 20, width - 20);
    y = constrain(y, 20, height - 20);
    
    // Update particles
    for (Particle p : particles) {
      float lifeT = (now - p.born) / float(p.life);
      p.x += p.vx * (1 + 0.5 * lifeT);
      p.y += p.vy * (1 + 0.5 * lifeT);
    }
    
    lastUpdate = now;
  }
  
  void render(PGraphics pg) {
    long now = millis();
    float t = min(1.0, (now - created) / lifetime);
    float baseR = 0.5 * (48 + (200 - 48) * easeOutCubic(t));
    
    pg.pushMatrix();
    pg.translate(x, y);
    
    // Draw halos
    pg.colorMode(HSB);
    for (int i = 0; i < 12; i++) {
      float layerFrac = 1 - i / 12.0;
      float alpha = pow(1 - t, 1.35) * 0.22 * layerFrac;
      float r = baseR * (1 + i * 0.14);
      pg.fill(hue, 90, 75, alpha * 255);
      pg.noStroke();
      pg.ellipse(0, 0, r * 2, r * 2);
    }
    pg.colorMode(RGB);
    
    // Draw particles
    for (Particle p : particles) {
      float lifeFrac = min(1.0, (now - p.born) / float(p.life));
      float alpha = (1 - lifeFrac) * 0.28 * (1 - t);
      pg.fill(255, 255, 255, alpha * 255);
      pg.noStroke();
      pg.ellipse(p.x, p.y, 1 + 2 * (1 - lifeFrac), 1 + 2 * (1 - lifeFrac));
    }
    
    pg.popMatrix();
  }
  
  float easeOutCubic(float x) {
    return 1 - pow(1 - x, 3);
  }
}

// ============================================================
// PARTICLE CLASS
// ============================================================
class Particle {
  float x, y, vx, vy;
  float life;
  long born;
  
  Particle(float x, float y, float vx, float vy, float life, long born) {
    this.x = x;
    this.y = y;
    this.vx = vx;
    this.vy = vy;
    this.life = life;
    this.born = born;
  }
}

float easeOutCubic(float x) {
  return 1 - pow(1 - x, 3);
}
