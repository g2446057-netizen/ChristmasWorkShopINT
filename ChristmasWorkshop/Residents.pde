class Resident {
  final int id;
  final boolean santa;
  final float home, attention, delay, speed;
  float x, y, vx, vy, grabX, grabY, recovery, blocked, glance, lookX, lookY;
  float waypoint, stepClock, thanks, patrolPause;
  int direction = 1, snowJob = -1;
  boolean airborne, highFlight, parachute, walking, carrying, waving;
  Hand owner;
  Gift assignment;
  String state = "IDLE";

  Resident(int id, float x) {
    this.id = id;
    santa = id < 3;
    this.x = home = x;
    waypoint = x;
    attention = 90 + (id * 17 % 71);
    delay = .2f + (id * 7 % 15) * .02f;
    speed = (santa ? 40 : 71) + (id * 5 % 21);
    y = surfaceAt(x);
  }
  float height() { return santa ? 89 : 74; }

  void dropWork() {
    if (assignment != null) {
      if (carrying) {
        assignment.x = x;
        assignment.y = surfaceAt(x) - 9;
      }
      assignment.carrier = null;
      assignment = null;
    }
    carrying = false;
    snowJob = -1;
  }

  void step(float dt) {
    look(dt);
    walking = false;
    thanks = max(0, thanks - dt);
    if (owner != null) {
      state = "HELD";
      return;
    }
    if (airborne) {
      fly(dt);
      return;
    }
    if (recovery > 0) {
      recovery -= dt;
      state = "RECOVER";
      return;
    }
    y = surfaceAt(x);
    if (!santa && snowJob < 0 && assignment == null) chooseSnow();
    if (snowJob >= 0) {
      shovel(dt);
      return;
    }
    if (!santa && assignment == null) reserveGift();
    if (assignment != null) {
      deliver(dt);
      return;
    }
    if (santa && id == 1) {
      state = "PACK";
      if (abs(x - DEPOT) > 6) walkTo(DEPOT, dt);
      return;
    }
    if (abs(x - waypoint) < 5 || blocked > 4) {
      if (blocked <= 4 && (patrolPause += dt) < 1.5f) {
        state = "IDLE";
        return;
      }
      waypoint = constrain(home + random(-118, 118), 45, WORLD_W - 45);
      patrolPause = blocked = 0;
    }
    state = "WALK";
    walkTo(waypoint, dt);
  }

  void look(float dt) {
    Hand closest = null;
    float best = attention;
    for (Hand hand : hands) {
      float distance = dist(x, y - height() * .68f, hand.x, hand.y);
      if (hand.visible && distance < best) {
        best = distance;
        closest = hand;
      }
    }
    if (closest == null) {
      glance = max(0, glance - dt * 3);
      if (glance <= delay) {
        lookX = lerp(lookX, 0, .12f);
        lookY = lerp(lookY, 0, .12f);
      }
    } else {
      glance += dt;
      if (glance >= delay) {
        lookX = lerp(lookX, constrain((closest.x - x) / 24, -3, 3), .18f);
        lookY = lerp(lookY, constrain((closest.y - (y - height() * .7f)) / 22, -3, 2), .18f);
      }
    }
    waving = (glance > 1.0f + id * .095f && glance < 2.65f) || thanks > 0;
  }

  void fly(float dt) {
    if (surfaceAt(x) - y > WORLD_H * .25f) highFlight = true;
    if (highFlight && vy >= 0 && !parachute) {
      parachute = true;
      effect("chute");
    }
    state = parachute ? "CHUTE" : "AIR";
    vy = parachute ? min(104, vy + 240 * dt) : vy + 720 * dt;
    if (parachute) vx *= .96f;
    x = constrain(x + vx * dt, 27, WORLD_W - 27);
    y += vy * dt;
    if (y < height() + 8) {
      y = height() + 8;
      vy = max(vy, 0);
    }
    if (y >= surfaceAt(x)) {
      y = surfaceAt(x);
      airborne = parachute = false;
      recovery = .7f;
      puff(x, y);
      effect("land");
    }
  }

  void reserveGift() {
    float best = Float.MAX_VALUE;
    for (Gift box : gifts) {
      if (!box.landed || box.carrier != null || box.delivered) continue;
      float distance = abs(box.x - x);
      if (distance < best) {
        assignment = box;
        best = distance;
      }
    }
    if (assignment != null) assignment.carrier = this;
  }

  void deliver(float dt) {
    if (!carrying) {
      state = "COLLECT";
      if (abs(x - assignment.x) <= 14) {
        carrying = true;
        if (assignment.visitor) {
          thanks = .85f;
          effect("thanks");
        }
      } else walkTo(assignment.x, dt);
    } else {
      state = "CARRY";
      if (abs(x - DEPOT) < 19) {
        Resident packer = residents.get(1);
        if (packer.owner == null && !packer.airborne && abs(packer.x - DEPOT) < 35) {
          assignment.delivered = true;
          bagCount++;
          effect("pack");
          dropWork();
        }
      } else walkTo(DEPOT, dt);
    }
  }

  void chooseSnow() {
    float best = Float.MAX_VALUE;
    for (int i = 0; i < snowbank.length; i++) {
      if (snowbank[i] < 24) continue;
      boolean reserved = false;
      for (Resident other : residents) {
        if (other != this && other.snowJob >= 0 && abs(other.snowJob - i) <= 4) reserved = true;
      }
      float travel = abs((i + .5f) * CELL - x);
      if (!reserved && travel < best) {
        snowJob = i;
        best = travel;
      }
    }
  }

  void shovel(float dt) {
    float target = (snowJob + .5f) * CELL;
    state = "SHOVEL";
    if (abs(x - target) > 40 && walkTo(target, dt)) return;
    if (abs(x - target) > 55) snowJob = cellAt(x + direction * 22);
    for (int i = max(0, snowJob - 2); i <= min(snowbank.length - 1, snowJob + 2); i++) {
      snowbank[i] = max(0, snowbank[i] - dt * 19);
    }
    if (snowbank[snowJob] <= 16) snowJob = -1;
    if (workSound <= 0) {
      workSound = .45f;
      puff(x + direction * 21, surfaceAt(x));
      effect("shovel");
    }
  }

  boolean walkTo(float target, float dt) {
    direction = target >= x ? 1 : -1;
    int ahead = cellAt(x + direction * 17);
    if (snowbank[ahead] >= (blocked > 0 ? 16 : 24)) {
      blocked += dt;
      state = "BLOCKED";
      if (!santa && blocked >= .65f && snowJob < 0) snowJob = ahead;
      return false;
    }
    blocked = 0;
    x += direction * min(abs(target - x), speed * dt);
    y = surfaceAt(x);
    walking = true;
    if ((stepClock += dt) >= .32f) {
      stepClock = 0;
      if (traces.size() >= 90) traces.remove(0);
      traces.add(new Trace(x, y + 3));
      if (workSound <= 0) {
        effect("step");
        workSound = .2f;
      }
    }
    return true;
  }
}
