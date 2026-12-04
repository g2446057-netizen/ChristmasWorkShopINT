HashMap<String, Clip> clips = new HashMap<String, Clip>();
final String[] ambientLayers = {"music", "wind"};
int lastEffect = -1000;

void initSound() {
  String[] sounds = {"music", "wind", "grab", "throw", "chute", "land", "snow",
    "gift", "thanks", "pack", "sleigh", "step", "shovel"};
  for (String name : sounds) {
    File file = new File(dataPath("sound/" + name + ".wav"));
    if (!file.isFile()) continue;
    Clip clip = null;
    try (var audio = AudioSystem.getAudioInputStream(file)) {
      clip = AudioSystem.getClip();
      clip.open(audio);
      if (clip.isControlSupported(FloatControl.Type.MASTER_GAIN)) {
        var gain = (FloatControl) clip.getControl(FloatControl.Type.MASTER_GAIN);
        gain.setValue(constrain(name.equals("music") ? -6 : -10, gain.getMinimum(), gain.getMaximum()));
      }
      clips.put(name, clip);
    } catch (Exception problem) {
      if (clip != null) clip.close();
      println("Audio unavailable for " + name + ": " + problem.getMessage());
    }
  }
  for (String layer : ambientLayers) {
    Clip clip = clips.get(layer);
    if (clip != null) clip.loop(Clip.LOOP_CONTINUOUSLY);
  }
}

void effect(String name) {
  if (muted) return;
  Clip clip = clips.get(name);
  int active = 0;
  for (String key : clips.keySet()) {
    if (!key.equals("music") && !key.equals("wind") && clips.get(key).isRunning()) active++;
  }
  boolean accent = name.equals("grab") || name.equals("throw") || name.equals("sleigh");
  if (clip == null || clip.isRunning() || active >= (accent ? 6 : 4) ||
      (!accent && millis() - lastEffect < 40)) return;
  clip.setFramePosition(0);
  clip.start();
  lastEffect = millis();
}

void toggleSound() {
  muted = !muted;
  for (String name : clips.keySet()) {
    Clip clip = clips.get(name);
    if (muted) clip.stop();
    else if (name.equals("music") || name.equals("wind")) clip.loop(Clip.LOOP_CONTINUOUSLY);
  }
}
