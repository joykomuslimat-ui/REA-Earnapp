"""
Build script — compiles LiteEarnApp into a single .exe via PyInstaller
Run: python build.py
"""
import subprocess
import sys
import os

PYTHON = sys.executable
ROOT   = os.path.dirname(os.path.abspath(__file__))

cmd = [
    PYTHON, "-m", "PyInstaller",
    "--onefile",
    "--windowed",
    "--name", "LiteEarnApp",
    "--add-data", f"{ROOT}/assets;assets",
    "--hidden-import", "ttkbootstrap",
    "--hidden-import", "PIL",
    "--clean",
    "--noconfirm",
    os.path.join(ROOT, "app.py")
]

print("Building LiteEarnApp.exe …")
result = subprocess.run(cmd, cwd=ROOT)
if result.returncode == 0:
    print("\n✅ Build successful!")
    print(f"   Output: {ROOT}\\dist\\LiteEarnApp.exe")
else:
    print("\n❌ Build failed.")
    sys.exit(1)
