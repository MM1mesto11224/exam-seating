#!/usr/bin/env python3
"""يضيف توقيع الإصدار (release) إلى مشروع أندرويد ليستخدم key.properties.
يعمل مع build.gradle.kts و build.gradle. يمكن تشغيله أكثر من مرة بأمان."""
import pathlib, re, sys

app = pathlib.Path("android/app")
kts = app / "build.gradle.kts"
groovy = app / "build.gradle"
if kts.exists():
    f, is_kts = kts, True
elif groovy.exists():
    f, is_kts = groovy, False
else:
    sys.exit("لم أجد android/app/build.gradle - نفّذ flutter create . أولاً")

s = f.read_text(encoding="utf-8")
if "keystoreProperties" in s:
    print("التوقيع مُعدّ مسبقاً"); sys.exit(0)

if is_kts:
    s = "import java.util.Properties\nimport java.io.FileInputStream\n\n" + s
    load = '''
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}
'''
    signing = '''    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = keystoreProperties["storeFile"]?.let { file(it as String) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }
'''
    s = re.sub(r"signingConfig\s*=\s*signingConfigs\.getByName\(\"debug\"\)",
               'signingConfig = signingConfigs.getByName("release")', s)
else:
    load = '''
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}
'''
    signing = '''    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
'''
    s = re.sub(r"signingConfig\s+signingConfigs\.debug", "signingConfig signingConfigs.release", s)

# أدخل قراءة الخصائص قبل كتلة android، وكتلة signingConfigs قبل buildTypes
s = re.sub(r"(\nandroid\s*\{)", load + r"\1", s, count=1)
s = re.sub(r"(\n\s*buildTypes\s*\{)", "\n" + signing + r"\1", s, count=1)
f.write_text(s, encoding="utf-8")
print("تم تعديل", f)
