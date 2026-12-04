final int[] houseX = {20, 330, 745, 1055};
final int[] houseW = {302, 255, 295, 205};
final int[] houseY = {248, 320, 220, 315};
final int[] coats = {0xffb63a48, 0xffa92d48, 0xffc44c45, 0xff286f65, 0xff3e8b71, 0xff467298,
  0xff883c6f, 0xff337d82, 0xff8056a2};

void buildVillage() {
  village = createGraphics(WORLD_W, WORLD_H, JAVA2D);
  PGraphics pg = village;
  pg.beginDraw();
  for (int y = 0; y < WORLD_H; y++) {
    float depth = y / 720f;
    pg.stroke(lerp(16, 105, depth), lerp(21, 78, depth), lerp(47, 117, depth));
    pg.line(0, y, WORLD_W, y);
  }
  pg.noStroke();
  for (int i = 0; i < 82; i++) {
    int x = (i * 157 + 89) % WORLD_W;
    int y = (i * 77 + 17) % 360;
    pg.fill(255, 234, 205, 55 + i % 4 * 33);
    pg.circle(x, y, 1.4f + (i % 7 == 0 ? 2 : 0));
  }
  pg.fill(255, 232, 187);
  pg.circle(662, 118, 69);
  pg.fill(35, 37, 70);
  pg.circle(683, 105, 61);
  for (int i = 0; i < 10; i++) {
    int x = i * 142 - 25;
    int y = 302 + i * 43 % 105;
    pg.fill(58, 57, 89);
    pg.rect(x, y, 99, 305);
    pg.triangle(x - 13, y, x + 45, y - 65, x + 109, y);
    pg.fill(168, 140, 139);
    pg.rect(x + 22, y + 36, 13, 23, 3);
    pg.rect(x + 56, y + 103, 13, 23, 3);
  }
  for (int i = 0; i < 4; i++) house(pg, i);
  pg.fill(144, 155, 188);
  pg.rect(0, 584, WORLD_W, 136);
  pg.fill(186, 191, 213);
  pg.rect(0, 592, WORLD_W, 67);
  for (int i = 0; i < 25; i++) {
    int x = i * 57 - 12;
    pg.fill(142, 151, 183, 100);
    pg.rect(x, 608 + (i % 3) * 5, 39, 7, 5);
  }
  tree(pg, 640, 593, 192);
  tree(pg, 1228, 595, 97);
  lamp(pg, 365, 594);
  lamp(pg, 922, 591);
  pg.endDraw();
}

void house(PGraphics pg, int i) {
  int x = houseX[i], y = houseY[i], w = houseW[i], base = 585;
  pg.fill(93 + i * 9, 60 + i * 6, 73 + i * 5);
  pg.rect(x, y, w, base - y);
  pg.fill(116 + 9 * i, 72 + 8 * i, 79 + i * 6);
  pg.rect(x + 9, y + 10, w - 25, base - y - 14);
  pg.fill(61, 47, 66);
  pg.rect(x + w - 18, y + 3, 18, base - y);
  pg.fill(141, 92, 91);
  pg.rect(x + w - 64, y - 113, 29, 82);
  pg.fill(220, 225, 241);
  pg.rect(x + w - 68, y - 115, 37, 9, 4);
  for (int row = y + 29; row < base - 4; row += 14) {
    pg.stroke(47, 37, 51, 28);
    pg.line(x + 8, row, x + w - 18, row);
    for (int col = x + 20 + row % 3 * 8; col < x + w - 20; col += 39) {
      pg.line(col, row, col, row + 6);
    }
  }
  pg.noStroke();
  pg.fill(54, 44, 63);
  pg.triangle(x - 15, y + 15, x + w * .46f, y - 118, x + w + 12, y + 15);
  pg.fill(210, 217, 238);
  pg.beginShape();
  pg.vertex(x - 17, y + 9);
  pg.vertex(x + w * .46f, y - 122);
  pg.vertex(x + w + 13, y + 9);
  pg.vertex(x + w + 4, y + 16);
  pg.vertex(x + w * .46f, y - 100);
  pg.vertex(x - 4, y + 17);
  pg.endShape(CLOSE);
  if (i % 2 == 0) pg.fill(116, 83, 93);
  else pg.fill(89, 70, 90);
  pg.triangle(x + 13, y + 8, x + w * .46f, y - 95, x + w - 13, y + 8);
  pg.stroke(48, 36, 57);
  pg.strokeWeight(5);
  pg.line(x + w * .46f, y - 86, x + w * .46f, y + 8);
  pg.line(x + 38, y - 8, x + w - 45, y - 8);
  pg.line(x + w * .46f - 50, y + 3, x + w * .46f - 14, y - 44);
  pg.line(x + w * .46f + 48, y + 4, x + w * .46f + 16, y - 43);
  pg.noStroke();
  pg.fill(249, 193, 116);
  pg.ellipse(x + w * .46f, y - 48, 20, 22);
  pg.fill(102, 58, 62);
  pg.rect(x + w * .46f - 1, y - 58, 3, 20);
  pg.strokeWeight(1);
  for (int row = y + 47; row < 470; row += 82) {
    for (int col = x + 34; col < x + w - 35; col += 66) window(pg, col, row);
  }
  pg.stroke(66, 106, 90);
  pg.strokeWeight(7);
  pg.noFill();
  pg.arc(x + w * .43f + 30, 512, 80, 55, PI, TWO_PI);
  pg.strokeWeight(1);
  pg.noStroke();
  pg.fill(248, 207, 130);
  for (int bulb = 0; bulb < 7; bulb++) {
    float angle = PI + bulb * PI / 6;
    pg.circle(x + w * .43f + 30 + 40 * cos(angle), 512 + 27 * sin(angle), 4);
  }
  pg.fill(53, 43, 58);
  pg.rect(x + w * .43f, 502, 62, 83, 12, 12, 0, 0);
  pg.fill(105, 68, 61);
  pg.rect(x + w * .43f + 6, 509, 50, 76, 9, 9, 0, 0);
  pg.fill(244, 175, 98);
  pg.circle(x + w * .43f + 44, 551, 6);
  pg.fill(52, 42, 58);
  pg.rect(x + w * .43f - 19, 473, 100, 22, 4);
  pg.textAlign(CENTER, CENTER);
  pg.textSize(11);
  pg.fill(248, 206, 148);
  pg.text(jobs[i], x + w * .43f + 31, 483);
  for (int j = 0; j < w; j += 12) {
    float fy = y + 20 + 12 * sin(j * PI / w);
    halo(pg, x + j, fy, 16);
    pg.fill(255, 221, 150);
    pg.circle(x + j, fy, 4);
  }
}

void window(PGraphics pg, float x, float y) {
  halo(pg, x + 19, y + 22, 88);
  pg.fill(63, 41, 55);
  pg.rect(x - 4, y - 4, 44, 51, 10);
  pg.fill(254, 186, 106);
  pg.rect(x, y, 36, 43, 7);
  pg.fill(255, 218, 146);
  pg.rect(x + 3, y + 4, 30, 19, 5);
  pg.fill(111, 67, 57);
  pg.rect(x + 16, y, 4, 44);
  pg.rect(x, y + 18, 36, 4);
  pg.fill(223, 226, 244);
  pg.rect(x - 4, y + 42, 44, 5, 3);
}

void halo(PGraphics pg, float x, float y, float size) {
  for (int s = 4; s > 0; s--) {
    pg.fill(255, 161, 76, 9 + (4 - s) * 3);
    pg.circle(x, y, size * s / 4);
  }
}

void tree(PGraphics pg, float x, float y, float h) {
  pg.fill(84, 62, 60);
  pg.rect(x - 7, y - 32, 14, 32);
  for (int i = 3; i >= 0; i--) {
    float yy = y - h + i * h * .19f;
    float span = h * (.16f + i * .055f);
    pg.fill(36 + i * 3, 79 + i * 3, 77 + i * 3);
    pg.triangle(x, yy, x - span, yy + h * .36f, x + span, yy + h * .36f);
    for (int j = -2; j <= 2; j++) {
      float lx = x + span * .33f * j;
      float ly = yy + h * (.22f + abs(j) * .031f);
      halo(pg, lx, ly, 20);
      pg.fill(255, 210, 121);
      pg.circle(lx, ly, 4.6f);
    }
  }
  pg.fill(255, 223, 144);
  pg.quad(x, y-h-9, x+7, y-h+1, x, y-h+12, x-7, y-h+1);
}
void lamp(PGraphics pg, float x, float y) {
  pg.fill(52, 50, 62);
  pg.rect(x - 3, y - 101, 6, 101);
  halo(pg, x, y - 102, 125);
  pg.fill(255, 225, 156);
  pg.rect(x - 8, y - 116, 16, 23, 3);
  pg.fill(58, 43, 51);
  pg.triangle(x - 13, y - 115, x, y - 127, x + 13, y - 115);
}

void drawWorld() {
  image(village, 0, 0);
  noStroke();
  for (int i = 0; i < 4; i++) {
    float chimney = houseX[i] + houseW[i] - 50;
    for (int j = 0; j < 6; j++) {
      float phase = (worldTime * .20f + j / 6f) % 1;
      fill(206, 189, 215, 37 * (1 - phase));
      ellipse(chimney + phase * 55, houseY[i] - 118 - phase * 100, 17 + phase * 57, 12 + phase * 25);
    }
    for (int j = 0; j < 7; j++) {
      float phase = i * 3 + j + worldTime * 1.7f;
      fill(255, 224, 150, 80 + 67 * sin(phase));
      circle(houseX[i] + 15 + j * 26, houseY[i] + 27, 3 + 1.4f * sin(phase));
    }
  }
  drawStreetDetails();
  fill(223, 230, 247);
  beginShape();
  vertex(0, WORLD_H);
  for (int i = 0; i < snowbank.length; i++) vertex(i * CELL, GROUND - snowbank[i]);
  vertex(WORLD_W, surfaceAt(WORLD_W - 1));
  vertex(WORLD_W, WORLD_H);
  endShape(CLOSE);
  for (Trace trace : traces) {
    fill(120, 145, 175, min(55, trace.life * 8) * (abs(trace.y - surfaceAt(trace.x)) > 5 ? .25f : 1));
    ellipse(trace.x, trace.y, 10, 3);
  }
  for (int i = 0; i < 46; i++) {
    float x = (i * 127 + worldTime * (4 + i % 4)) % WORLD_W;
    float y = (i * 97 + worldTime * (10 + i % 11)) % WORLD_H;
    fill(245, 248, 255, 95 + i % 5 * 20);
    circle(x, y, 1.5f + i % 4);
  }
  for (Gift box : gifts) if (box.carrier == null || !box.carrier.carrying) drawGift(box);
  for (Resident person : residents) drawResident(person);
  for (Gift box : gifts) if (box.carrier != null && box.carrier.carrying) drawGift(box);
  for (Flake flake : flakes) {
    fill(249, 252, 255, flake.accumulates ? 235 : 160);
    circle(flake.x, flake.y, flake.size);
  }
  if (sleighTime >= 0) drawSleigh();
}

void drawStreetDetails() {
  for (int i = 0; i < 9; i++) {
    float x = 483 + i * 29;
    float y = 261 + 29 * sin(i * PI / 8);
    stroke(152, 128, 145);
    if (i < 8) line(x, y, x + 29, 261 + 29 * sin((i + 1) * PI / 8));
    noStroke();
    fill(i % 2 == 0 ? color(182, 88, 89) : color(224, 177, 109));
    triangle(x, y, x + 13, y, x + 7 + 4 * sin(worldTime * 2.4f + i), y + 16);
  }
  float shadow = (worldTime * 12) % 37;
  fill(114, 71, 67, 157);
  if (shadow > 4 && shadow < 30) {
    ellipse(62 + shadow, 315, 9, 15);
    circle(62 + shadow, 305, 7);
  }
}

void drawGift(Gift box) {
  pushMatrix();
  translate(box.x, box.y);
  noStroke();
  rectMode(CENTER);
  fill(box.tint);
  rect(0, 1, 22, 17, 3);
  fill(255, 222, 151);
  rect(0, 0, 4, 19);
  rect(0, -3, 24, 4);
  ellipse(-3, -10, 6, 4);
  ellipse(3, -10, 6, 4);
  rectMode(CORNER);
  popMatrix();
}

void drawResident(Resident p) {
  float step = p.walking ? sin(worldTime * 13 + p.id) * 7 : 0;
  float heightScale = p.height() / 83f;
  float bob = p.walking ? abs(step) * -.23f : sin(worldTime * 2 + p.id) * .9f;
  noStroke();
  fill(68, 76, 105, p.airborne || p.owner != null ? 45 : 105);
  ellipse(p.x, surfaceAt(p.x) + 2, 43, 10);
  pushMatrix();
  translate(p.x, p.y + bob);
  scale(heightScale);
  if (p.recovery > .46f) rotate(p.direction * .42f);
  if (p.parachute) {
    stroke(244, 220, 164);
    strokeWeight(1.5f);
    line(-41, -110, -14, -40);
    line(41, -110, 14, -40);
    noStroke();
    fill(217, 83, 99);
    arc(0, -111, 85, 64, PI, TWO_PI, CHORD);
    fill(250, 197, 145);
    arc(0, -111, 37, 64, PI, TWO_PI, CHORD);
  }
  fill(56, 43, 64);
  ellipse(-12 + step, -5, 20, 10);
  ellipse(12 - step, -5, 20, 10);
  int coat = coats[p.id];
  if (p.santa) {
    fill(151, 97, 69);
    ellipse(-22, -31, 28, 39);
  }
  fill(lerpColor(coat, color(25, 28, 45), .24f));
  ellipse(0, -28, 47, 43);
  fill(coat);
  ellipse(-3, -31, 40, 37);
  float armSwing = p.owner != null || p.airborne ? 2.3f :
    p.waving ? 2 + .35f * sin(worldTime * 16) : p.snowJob >= 0 ? .8f + .45f * sin(worldTime * 11) : step * .07f;
  arm(-17, -39, -1, armSwing, coat);
  arm(17, -39, 1, p.waving ? armSwing : armSwing * .65f, coat);
  fill(56, 40, 56);
  rect(-19, -23, 38, 6, 3);
  fill(247, 196, 106);
  rect(-4, -24, 8, 8, 2);
  float turn = p.glance > .5f + (p.id % 4) * .08f ? p.lookX * .8f : 0;
  translate(turn, 0);
  fill(231, 159, 126);
  ellipse(-19, -53, 13, 12);
  ellipse(19, -53, 13, 12);
  fill(246, 187, 149);
  ellipse(0, -54, 38, 36);
  if (p.santa) {
    fill(255, 240, 225);
    ellipse(0, -43, 34, 25);
  }
  if (p.owner != null || p.airborne || p.blocked > .2f) {
    fill(113, 53, 70);
    ellipse(0, -43, 7, 8);
  }
  fill(54, 38, 53);
  float blink = (worldTime + p.id * .68f) % 4.8f < .14f ? 1 : 5;
  ellipse(-8 + p.lookX, -56 + p.lookY, 4, blink);
  ellipse(8 + p.lookX, -56 + p.lookY, 4, blink);
  fill(221, 130, 116);
  ellipse(0, -50, 8, 6);
  fill(coat);
  triangle(-22, -62, p.santa ? 5 : -4, -92, 23, -63);
  fill(p.santa ? color(254, 235, 221) : color(239, 190, 121));
  rect(-22, -66, 44, 8, 5);
  circle(p.santa ? 5 : -4, -90, 10);
  if (p.snowJob >= 0 && p.state.equals("SHOVEL")) {
    stroke(142, 91, 66);
    strokeWeight(4);
    line(p.direction * 15, -28, p.direction * 33, -3);
    noStroke();
    fill(105, 139, 161);
    ellipse(p.direction * 34, -4, 14, 8);
  }
  popMatrix();
  if (debug) {
    noFill();
    stroke(255, 194, 119, 100);
    circle(p.x, p.y - p.height() * .68f, p.attention * 2);
    stroke(110, 220, 255, 160);
    rect(p.x - 35, p.y - p.height(), 70, p.height());
    fill(35, 34, 55);
    text(p.id + " " + p.state + (p.owner != null ? "*" : ""), p.x - 22, p.y + 19);
  }
}

void arm(float x, float y, int side, float angle, int coat) {
  pushMatrix();
  translate(x, y);
  rotate(-side * angle);
  fill(coat);
  ellipse(side * 4, 8, 13, 24);
  fill(251, 197, 158);
  ellipse(side * 4, 19, 10, 10);
  popMatrix();
}

void drawSleigh() {
  float x = DEPOT + sleighTime * 130;
  float y = 564 - sleighTime * 73;
  pushMatrix();
  translate(x, y);
  noStroke();
  fill(211, 71, 86);
  rect(-61, -23, 85, 31, 12);
  fill(255, 212, 131);
  rect(-65, 11, 98, 5, 3);
  stroke(255, 205, 135);
  line(20, -12, 68, -18);
  noStroke();
  fill(167, 116, 93);
  ellipse(71, -19, 44, 21);
  ellipse(93, -28, 23, 17);
  fill(255, 211, 126);
  circle(104, -29, 6);
  popMatrix();
}

void drawInputs() {
  if (freshInput()) for (Probe probe : probes) {
    float x = probe.u * WORLD_W, y = probe.v * WORLD_H;
    if (probe.kind == 1) {
      noStroke();
      for (int i = 0; i < 6; i++) {
        float angle = worldTime * 3 + i * TWO_PI / 6;
        fill(255, 219, 139, 170);
        circle(x + 13 * cos(angle), y + 10 * sin(angle), 3 + i % 3);
      }
    }
    if (debug) drawProbe(x, y, color(124, 224, 255),
      probe.kind == 1 ? "ArUco " + probe.id + " / " + sensorMode : "Hand " + probe.id);
  }
  if (mousePreview && hands[2].visible) {
    noFill();
    stroke(245, 219, 163);
    circle(hands[2].x, hands[2].y, hands[2].closed ? 13 : 23);
  }
}
