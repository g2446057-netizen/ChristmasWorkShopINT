final float GROUND = 646;
final int CELL = 8;
final float DEPOT = 1025, FACTORY = 215;
final float[] snowbank = new float[WORLD_W / CELL];
final ArrayList<Resident> residents = new ArrayList<Resident>();
final ArrayList<Flake> flakes = new ArrayList<Flake>();
final ArrayList<Gift> gifts = new ArrayList<Gift>();
final ArrayList<Trace> traces = new ArrayList<Trace>();
final Hand[] hands = {new Hand(), new Hand(), new Hand()};
float worldTime, factoryTime = 2, sleighTime = -1, sleighCooldown, workSound;
int bagCount, sensorMode;
PGraphics village;
final String[] jobs = {"WORKSHOP", "STOREHOUSE", "DISPATCH", "STABLE"};

void initWorld() {
  for (int i = 0; i < snowbank.length; i++) snowbank[i] = 3 + 2 * sin(i * .18f);
  float[] positions = {490, DEPOT, 1110, 235, 325, 455, 615, 765, 890};
  for (int i = 0; i < positions.length; i++) residents.add(new Resident(i, positions[i]));
  buildVillage();
}

int cellAt(float x) {
  return constrain(floor(x / CELL), 0, snowbank.length - 1);
}
float surfaceAt(float x) {
  return GROUND - snowbank[cellAt(x)];
}
boolean freshInput() {
  return millis() - lastFrame <= TIMEOUT_MS;
}

void updateWorld(float dt) {
  worldTime += dt;
  updateHands(dt);
  if ((factoryTime -= dt) <= 0) {
    factoryTime = 8;
    if (gifts.size() < 20) gifts.add(new Gift(FACTORY, GROUND - 48, false));
  }
  if (bagCount >= 6 && sleighTime < 0 && sleighCooldown <= 0) {
    bagCount -= 6;
    sleighTime = 0;
    effect("sleigh");
  }
  if (sleighTime >= 0 && (sleighTime += dt) > 5) {
    sleighTime = -1;
    sleighCooldown = 3;
  }
  sleighCooldown -= dt;
  workSound -= dt;
  for (Gift box : gifts) box.step(dt);
  for (Resident person : residents) person.step(dt);
  gifts.removeIf(box -> box.delivered);
  for (int i = flakes.size() - 1; i >= 0; i--) {
    Flake flake = flakes.get(i);
    flake.step(dt);
    if (flake.y >= surfaceAt(flake.x) || flake.x < 0 || flake.x >= WORLD_W) {
      if (flake.accumulates && flake.x >= 0 && flake.x < WORLD_W) {
        int cell = cellAt(flake.x);
        snowbank[cell] = min(64, snowbank[cell] + 1.65f);
      }
      flakes.remove(i);
    }
  }
  for (Trace trace : traces) trace.life -= dt;
  traces.removeIf(trace -> trace.life <= 0);
}

void emitAt(boolean gift, float x, float y, int strength) {
  y = min(y, surfaceAt(x) - 26);
  if (gift) {
    for (int i = 0; i < strength && gifts.size() < 20; i++) {
      gifts.add(new Gift(constrain(x + (i - (strength - 1) * .5f) * 24, 14, WORLD_W - 14), y, true));
    }
  } else {
    int count = strength == 1 ? 8 : strength == 2 ? 24 : 40;
    for (int i = 0; i < count && flakes.size() < 600; i++) {
      flakes.add(new Flake(constrain(x + random(-22, 22), 2, WORLD_W - 2), y + random(-17, 12), true));
    }
    effect("snow");
  }
}

void puff(float x, float y) {
  for (int i = 0; i < 10 && flakes.size() < 600; i++) {
    flakes.add(new Flake(x + random(-15, 15), y - random(5, 15), false));
  }
}

void updateHands(float dt) {
  Probe[] seen = new Probe[2];
  if (freshInput()) {
    for (Probe probe : probes) {
      if ((probe.kind == 0 || probe.kind == 2) && probe.id >= 0 && probe.id < 2) seen[probe.id] = probe;
    }
  }
  for (int i = 0; i < 2; i++) {
    Probe probe = seen[i];
    if (probe == null) hands[i].lost();
    else hands[i].update(probe.u * WORLD_W, probe.v * WORLD_H, probe.kind == 2, dt);
  }
  if (mousePreview && cursorX() >= 0 && cursorX() < WORLD_W && cursorY() >= 0 && cursorY() < WORLD_H) {
    hands[2].update(cursorX(), cursorY(),
      mousePressed && mouseButton == LEFT, dt);
  } else hands[2].lost();
}

class Hand {
  float x, y, vx, vy, sampleX, sampleY;
  int lastSeen, sampleTime;
  boolean visible, closed, armed;
  Resident held;

  void lost() {
    visible = false;
    armed = false;
    if (held != null && millis() - lastSeen >= 200) release(false);
  }
  void update(float nextX, float nextY, boolean nextClosed, float dt) {
    int now = millis();
    if (!visible) {
      vx = vy = 0;
      sampleX = nextX;
      sampleY = nextY;
      sampleTime = now;
      if (held != null) release(false);
      closed = nextClosed;
    } else if (nextX != sampleX || nextY != sampleY || closed != nextClosed) {
      float interval = constrain((now - sampleTime) / 1000f, 1f / 60, .1f);
      vx = lerp(vx, (nextX - sampleX) / interval, .52f);
      vy = lerp(vy, (nextY - sampleY) / interval, .52f);
      sampleX = nextX;
      sampleY = nextY;
      sampleTime = now;
    } else if (now - sampleTime > 65) {
      vx *= .82f;
      vy *= .82f;
    }
    x = nextX;
    y = nextY;
    lastSeen = now;
    visible = true;
    if (nextClosed && !closed && armed) grab();
    if (!nextClosed) {
      if (closed) release(true);
      armed = true;
      if (abs(y - surfaceAt(x)) < 60 && abs(vx) >= 80 && abs(vx) > abs(vy)) sweep(dt);
    }
    closed = nextClosed;
    if (held != null) {
      held.x = constrain(x + held.grabX, 25, WORLD_W - 25);
      held.y = constrain(y + held.grabY, held.height() + 6, surfaceAt(held.x));
    }
  }
  void grab() {
    float best = Float.MAX_VALUE;
    Resident candidate = null;
    for (Resident person : residents) {
      float reach = abs(x - person.x);
      if (reach <= 35 && y <= person.y + 6 && y >= person.y - person.height() - 8 && reach <= best) {
        candidate = person;
        best = reach;
      }
    }
    if (candidate == null || candidate.owner != null || candidate.airborne || candidate.recovery > 0) return;
    held = candidate;
    vx = vy = 0;
    held.owner = this;
    held.grabX = held.x - x;
    held.grabY = held.y - y;
    held.dropWork();
    effect("grab");
  }
  void release(boolean intentional) {
    if (held == null) return;
    boolean toss = intentional && mag(vx, vy) >= 360;
    held.vx = toss ? constrain(vx, -1000, 1000) : 0;
    held.vy = toss ? constrain(vy, -1050, 700) : 0;
    held.airborne = true;
    held.owner = null;
    held.highFlight = false;
    if (toss) effect("throw");
    held = null;
  }
  void sweep(float dt) {
    int direction = vx > 0 ? 1 : -1;
    int center = cellAt(x);
    for (int offset = -2; offset <= 2; offset++) {
      int from = constrain(center + offset, 0, snowbank.length - 1);
      int to = constrain(from + direction * 4, 0, snowbank.length - 1);
      if (from == to) continue;
      float amount = min(min(snowbank[from], 42 * dt), 64 - snowbank[to]);
      snowbank[from] -= amount;
      snowbank[to] += amount;
    }
  }
}

class Gift {
  float x, y, vy;
  final boolean visitor;
  boolean delivered, landed;
  Resident carrier;
  final int tint = color(random(90, 240), random(65, 172), random(100, 210));
  Gift(float x, float y, boolean visitor) {
    this.x = x;
    this.y = y;
    this.visitor = visitor;
  }
  void step(float dt) {
    if (carrier != null && carrier.carrying) {
      x = carrier.x + carrier.direction * 22;
      y = carrier.y - 29;
      return;
    }
    if (y < surfaceAt(x) - 9) {
      vy += 420 * dt;
      y += vy * dt;
    } else {
      y = surfaceAt(x) - 9;
      if (!landed) effect("gift");
      landed = true;
      vy = 0;
    }
  }
}

class Flake {
  float x, y, vx = random(-45, 45), vy = random(85, 150), size = random(2, 6);
  boolean accumulates;
  Flake(float x, float y, boolean accumulates) {
    this.x = x;
    this.y = y;
    this.accumulates = accumulates;
    if (!accumulates) vy = -random(35, 100);
  }
  void step(float dt) {
    x += vx * dt;
    y += vy * dt;
    vy += (accumulates ? 42 : 430) * dt;
  }
}

class Trace {
  final float x, y;
  float life = 9;
  Trace(float x, float y) { this.x = x; this.y = y; }
}
