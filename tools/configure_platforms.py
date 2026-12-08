"""Apply camera description and Arabic app display name after flutter create."""
from pathlib import Path
import plistlib
import xml.etree.ElementTree as ET
root=Path(__file__).resolve().parents[1]
p=root/'ios/Runner/Info.plist'
if p.exists():
    with p.open('rb') as f: data=plistlib.load(f)
    data.update(CFBundleDisplayName='صيدلية العلا',NSCameraUsageDescription='التقاط صورة تجريبية للوصفة الطبية بعد موافقتك.',NSPhotoLibraryUsageDescription='اختيار صورة تجريبية للوصفة الطبية بعد موافقتك.')
    with p.open('wb') as f: plistlib.dump(data,f,sort_keys=False)
p=root/'android/app/src/main/AndroidManifest.xml'
if p.exists():
    uri='http://schemas.android.com/apk/res/android'
    ET.register_namespace('android',uri)
    tree=ET.parse(p)
    app=tree.getroot().find('application')
    if app is not None: app.set('{'+uri+'}label','صيدلية العلا')
    tree.write(p,encoding='utf-8',xml_declaration=True)
print('Platform metadata configured. Camera and file picker must be device-tested.')
