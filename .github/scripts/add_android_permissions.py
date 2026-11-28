import pathlib
import re
import sys

# Dijalankan di CI setelah `flutter create`, karena folder android/ dibuat di sana.

# 1. Tetapkan compileSdk modul app ke 35 dengan menambahkan blok konfigurasi di akhir file.
#    Gradle memakai nilai terakhir, jadi cara ini tidak bergantung pada format baris yang ada.
#    Library Bluetooth dan androidx butuh compileSdk minimal 34.
gradle_kts = pathlib.Path('android/app/build.gradle.kts')
gradle_groovy = pathlib.Path('android/app/build.gradle')

if gradle_kts.exists():
    target, block = gradle_kts, 'android {\n    compileSdk = 35\n}\n'
elif gradle_groovy.exists():
    target, block = gradle_groovy, 'android {\n    compileSdkVersion 35\n}\n'
else:
    sys.exit('File build.gradle modul app tidak ditemukan')

original = target.read_text(encoding='utf-8')
print('compileSdk yang ada sebelumnya:')
for line in original.splitlines():
    if re.search(r'compileSdk', line):
        print('  ' + line.strip())

target.write_text(original.rstrip('\n') + '\n\n' + block, encoding='utf-8')
print(f'Blok compileSdk 35 ditambahkan ke {target}')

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
block_perm = ''.join(
    f'    <uses-permission android:name="{p}" />\n'
    for p in permissions
    if p not in text
)

text, count = re.subn(
    r'(<manifest[^>]*>)',
    lambda m: m.group(1) + '\n' + block_perm.rstrip('\n'),
    text,
    count=1,
)
if count != 1:
    sys.exit('Tag <manifest> tidak ditemukan')

manifest.write_text(text, encoding='utf-8')
print('Izin Bluetooth dan Wi-Fi sudah ditambahkan')
