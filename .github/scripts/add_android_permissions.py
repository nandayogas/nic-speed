import pathlib
import re
import sys

# Dijalankan di CI setelah `flutter create`, karena folder android/ dibuat di sana.

# 1. Naikkan compileSdk modul app ke 35. Library Bluetooth dan androidx butuh minimal 34.
app_gradle_files = [
    pathlib.Path('android/app/build.gradle.kts'),
    pathlib.Path('android/app/build.gradle'),
]
changed = False
for gradle in app_gradle_files:
    if not gradle.exists():
        continue
    lines = gradle.read_text(encoding='utf-8').splitlines(keepends=True)
    new_lines = []
    for line in lines:
        if re.match(r'^\s*compileSdk', line):
            indent = re.match(r'^(\s*)', line).group(1)
            if gradle.suffix == '.kts':
                replacement = f'{indent}compileSdk = 35\n'
            else:
                replacement = f'{indent}compileSdk 35\n'
            print(f'{gradle}: {line.strip()}  ->  {replacement.strip()}')
            new_lines.append(replacement)
            changed = True
        else:
            new_lines.append(line)
    gradle.write_text(''.join(new_lines), encoding='utf-8')

if not changed:
    print('PERINGATAN: baris compileSdk tidak ditemukan di android/app/build.gradle*')

# 2. Tambahkan izin Bluetooth, lokasi, dan internet ke manifest.
manifest = pathlib.Path('android/app/src/main/AndroidManifest.xml')
text = manifest.read_text(encoding='utf-8')

permissions = [
    'android.permission.INTERNET',
    'android.permission.BLUETOOTH',
    'android.permission.BLUETOOTH_ADMIN',
    'android.permission.BLUETOOTH_SCAN',
    'android.permission.BLUETOOTH_CONNECT',
    'android.permission.ACCESS_FINE_LOCATION',
]
block = ''.join(
    f'    <uses-permission android:name="{p}" />\n'
    for p in permissions
    if p not in text
)

text, count = re.subn(
    r'(<manifest[^>]*>)',
    lambda m: m.group(1) + '\n' + block.rstrip('\n'),
    text,
    count=1,
)
if count != 1:
    sys.exit('Tag <manifest> tidak ditemukan')

manifest.write_text(text, encoding='utf-8')
print('Izin Bluetooth dan Wi-Fi sudah ditambahkan')
