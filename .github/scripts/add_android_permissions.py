import pathlib
import re
import sys

# Dijalankan di CI setelah `flutter create`, karena folder android/ dibuat di sana.

# 1. Naikkan compileSdk. Library Bluetooth dan androidx butuh minimal 34.
for gradle in [pathlib.Path('android/app/build.gradle.kts'), pathlib.Path('android/app/build.gradle')]:
    if gradle.exists():
        text = gradle.read_text(encoding='utf-8')
        new_text, n = re.subn(r'flutter\.compileSdkVersion', '35', text)
        gradle.write_text(new_text, encoding='utf-8')
        print(f'compileSdk diubah di {gradle} ({n} tempat)')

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
