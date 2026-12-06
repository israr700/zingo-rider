# Flutter ke banaye android project me: app ka naam, icon (agar tools/icon ho), light splash, link queries.
# Istemal: python3 tools/patch_android.py build_app "App Name" [#SPLASHCOLOR]
import sys, re, pathlib, shutil
root = pathlib.Path(sys.argv[1]) / "android/app/src/main"
label = sys.argv[2] if len(sys.argv) > 2 else "My App"
splash = sys.argv[3] if len(sys.argv) > 3 else "#FFFFFF"
here = pathlib.Path(__file__).parent

m = root / "AndroidManifest.xml"
s = m.read_text()
s = re.sub(r'android:label="[^"]*"', 'android:label="%s"' % label.replace('"', ''), s, count=1)
q = ('<intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>'
     '<intent><action android:name="android.intent.action.DIAL"/><data android:scheme="tel"/></intent>')
if "<queries>" in s:
    s = s.replace("<queries>", "<queries>" + q, 1)
else:
    s = s.replace("<application", "<queries>" + q + "</queries>\n    <application", 1)
m.write_text(s)

icons = here / "icon"
if icons.is_dir():
    for d in icons.iterdir():
        if (d / "ic_launcher.png").is_file():
            dst = root / "res" / d.name
            dst.mkdir(parents=True, exist_ok=True)
            shutil.copy(d / "ic_launcher.png", dst / "ic_launcher.png")

# 4th arg "icon" = splash ke beech mein app ka icon bhi
logo = ('  <item><bitmap android:gravity="center" android:src="@mipmap/ic_launcher"/></item>\n'
        if len(sys.argv) > 4 and sys.argv[4] == "icon" else '')
bg = ('<?xml version="1.0" encoding="utf-8"?>\n<layer-list xmlns:android="http://schemas.android.com/apk/res/android">\n'
      '  <item><shape><solid android:color="%s"/></shape></item>\n' % splash + logo + '</layer-list>\n')
for d in ("drawable", "drawable-v21"):
    p = root / "res" / d
    p.mkdir(parents=True, exist_ok=True)
    (p / "launch_background.xml").write_text(bg)
print("android patched:", label)

# compile every plugin against Android 36 (avoids "compileSdk required" errors from plugins)
FIX_KTS = """

// Zingo: compile every plugin against Android 36
subprojects {
    val zingoFix: Project.() -> Unit = {
        val ext = extensions.findByName("android")
        if (ext != null) {
            try {
                ext.javaClass.getMethod("compileSdkVersion", Int::class.javaPrimitiveType).invoke(ext, 36)
            } catch (e: Exception) {
                println("compileSdk fix skipped for " + name + ": " + e)
            }
        }
    }
    if (state.executed) zingoFix() else afterEvaluate { zingoFix() }
}
"""
FIX_GROOVY = """

// Zingo: compile every plugin against Android 36
subprojects {
    def zingoFix = { p -> if (p.extensions.findByName("android") != null) { p.android.compileSdkVersion 36 } }
    if (project.state.executed) { zingoFix(project) } else { project.afterEvaluate { zingoFix(it) } }
}
"""
import os as _os
for g in ['build.gradle.kts', 'build.gradle']:
    gp = pathlib.Path(sys.argv[1]) / 'android' / g
    if gp.exists():
        s2 = gp.read_text()
        if 'Zingo: compile every plugin' not in s2:
            gp.write_text(s2 + (FIX_KTS if g.endswith('.kts') else FIX_GROOVY))
print("plugins compileSdk fix done")
