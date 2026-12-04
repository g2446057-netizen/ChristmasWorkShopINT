import java.io.IOException;
import java.net.InetSocketAddress;
import java.nio.ByteBuffer;
import java.nio.channels.DatagramChannel;
import java.util.ArrayList;
import javax.sound.sampled.AudioSystem;
import javax.sound.sampled.Clip;
import javax.sound.sampled.FloatControl;
import java.io.File;
import java.util.HashMap;

final int PORT = 9000;
final int TIMEOUT_MS = 350;
final float INSET = 0.08f;
final ByteBuffer packet = ByteBuffer.allocate(256);
final ArrayList<Probe> probes = new ArrayList<Probe>();
DatagramChannel input;
boolean calibration = false;
boolean mousePreview = false;
boolean debug = false;
boolean muted = false;
int previousTick;
float accumulator;
final int WORLD_W = 1280, WORLD_H = 720;
int lastEmission = -1;
String status = "Waiting for input";
int lastFrame = -TIMEOUT_MS;

void settings() {
  if ("1".equals(System.getenv("CHRISTMAS_FULLSCREEN"))) {
    fullScreen(JAVA2D, Integer.parseInt(System.getenv().getOrDefault("CHRISTMAS_DISPLAY", "1")));
  } else {
    size(960, 540, JAVA2D);
  }
}

void setup() {
  surface.setTitle("The Christmas Workshop");
  initWorld();
  initSound();
  previousTick = millis();
  textSize(16);
  frameRate(60);
  try {
    input = DatagramChannel.open();
    input.configureBlocking(false);
    input.bind(new InetSocketAddress("127.0.0.1", PORT));
  } catch (IOException error) {
    status = "Cannot open UDP " + PORT + ": " + error.getMessage();
    input = null;
  }
}

void draw() {
  receiveInput();
  int now = millis();
  accumulator += min(0.07f, (now - previousTick) / 1000f);
  previousTick = now;
  while (accumulator >= 1f / 60) {
    if (!calibration) updateWorld(1f / 60);
    accumulator -= 1f / 60;
  }
  if (calibration) {
    background(20, 25, 49);
    target(INSET, INSET, "1");
    target(1 - INSET, INSET, "2");
    target(1 - INSET, 1 - INSET, "3");
    target(INSET, 1 - INSET, "4");
    fill(255);
    text("Select targets 1 to 4 in the camera preview", 16, 25);
    return;
  }
  background(9, 12, 24);
  pushMatrix();
  translate(viewLeft(), viewTop());
  scale(viewScale());
  drawWorld();
  drawInputs();
  popMatrix();
  if (debug) {
    noStroke();
    fill(10, 15, 25, 220);
    rect(8, 8, min(width - 16, 660), 66);
    fill(255);
    text(status + "  |  " + nf(frameRate, 0, 1) + " fps  |  Snow " + flakes.size()
      + "  |  Gifts " + gifts.size() + "  |  Bag " + bagCount, 16, 32);
    text("C calibration  D debug  M mouse  S snow  G gift  V mute", 16, 56);
  }
}

void target(float u, float v, String label) {
  drawProbe(viewLeft() + u * WORLD_W * viewScale(),
    viewTop() + v * WORLD_H * viewScale(), color(255), label);
}

void drawProbe(float x, float y, int ink, String label) {
  stroke(ink);
  strokeWeight(2);
  noFill();
  circle(x, y, 28);
  line(x - 20, y, x + 20, y);
  line(x, y - 20, x, y + 20);
  fill(ink);
  text(label, constrain(x + 18, 4, width - 100), constrain(y - 14, 20, height - 8));
}

float viewScale() { return min(width / (float) WORLD_W, height / (float) WORLD_H); }
float viewLeft() { return (width - WORLD_W * viewScale()) / 2; }
float viewTop() { return (height - WORLD_H * viewScale()) / 2; }
float cursorX() { return (mouseX - viewLeft()) / viewScale(); }
float cursorY() { return (mouseY - viewTop()) / viewScale(); }

void keyPressed() {
  if (key == 'c' || key == 'C') calibration = !calibration;
  if (key == 'm' || key == 'M') mousePreview = !mousePreview;
  if (key == 'd' || key == 'D') debug = !debug;
  if (key == 'v' || key == 'V') toggleSound();
  if (!calibration && (key == 's' || key == 'S' || key == 'g' || key == 'G')) {
    emitAt(key == 'g' || key == 'G', constrain(cursorX(), 20, WORLD_W - 20),
      constrain(cursorY(), 20, GROUND - 40), 2);
  }
}

void receiveInput() {
  if (input == null) return;
  try {
    for (int i = 0; i < 64; i++) {
      packet.clear();
      if (input.receive(packet) == null) break;
      packet.flip();
      readFrame(packet);
    }
  } catch (IOException error) {
    status = "UDP read failed: " + error.getMessage();
    return;
  }
  if (millis() - lastFrame > TIMEOUT_MS) {
    status = "Waiting for Python on UDP " + PORT;
    if (!probes.isEmpty()) lastEmission = -1;
    probes.clear();
  }
}

String oscString(ByteBuffer data) {
  StringBuilder value = new StringBuilder();
  while (data.hasRemaining()) {
    byte next = data.get();
    if (next == 0) {
      while (data.position() % 4 != 0) if (data.get() != 0) return "";
      return value.toString();
    }
    value.append((char)next);
  }
  return "";
}

void readFrame(ByteBuffer data) {
  try {
    if (!oscString(data).equals("/stage0/frame")) return;
    String types = oscString(data);
    if (!types.matches(",i(iiff){0,8}")) return;
    int count = data.getInt();
    if (count != (types.length() - 2) / 4 || data.remaining() != count * 16) return;
    ArrayList<Probe> next = new ArrayList<Probe>();
    for (int i = 0; i < count; i++) {
      int kind = data.getInt();
      int id = data.getInt();
      float u = data.getFloat();
      float v = data.getFloat();
      if ((kind >= 0 && kind <= 9) && u >= 0 && u <= 1 && v >= 0 && v <= 1) {
        if (kind <= 2) next.add(new Probe(kind, id, u, v));
        if (kind >= 3 && kind <= 8 && id != lastEmission) {
          lastEmission = id;
          if (!calibration) emitAt(kind >= 6, u * WORLD_W, v * WORLD_H, 1 + (kind - 3) % 3);
        }
        if (kind == 9) sensorMode = id;
      }
    }
    probes.clear();
    probes.addAll(next);
    lastFrame = millis();
    status = "Python connected   Points " + probes.size();
  } catch (java.nio.BufferUnderflowException ignored) {
    // Ignore a truncated datagram and keep the last complete frame.
  }
}

class Probe {
  final int kind, id;
  final float u, v;
  Probe(int kind, int id, float u, float v) {
    this.kind = kind;
    this.id = id;
    this.u = u;
    this.v = v;
  }
}
