import os, pathlib as p
res = p.Path('android/app/src/main/res')
def w(path, text):
    f = res / path; f.parent.mkdir(parents=True, exist_ok=True); f.write_text(text)
V = '<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="{s}dp" android:height="{s}dp" android:viewportWidth="108" android:viewportHeight="108">{b}</vector>'
moon = 'M62,24C44,24 30,37 30,54s14,30 32,30c8,0 15,-3 20,-8c-4,2 -8,3 -13,3c-15,0 -26,-11 -26,-25s11,-25 26,-25c5,0 9,1 13,3c-5,-5 -12,-8 -20,-8z'
star = 'M72,43l3,8l8,3l-8,3l-3,8l-3,-8l-8,-3l8,-3z'
w('drawable/ic_launcher.xml', V.format(s=108, b=f'<path android:fillColor="#12463B" android:pathData="M0,0h108v108h-108z"/><path android:fillColor="#C9A24B" android:pathData="{moon}{star}"/>'))
w('drawable/ic_stat.xml', V.format(s=24, b=f'<path android:fillColor="#FFFFFF" android:pathData="{moon}{star}"/>'))
N = 'com.dexterous.flutterlocalnotifications.'
perms = ''.join(f'<uses-permission android:name="android.permission.{x}"/>' for x in ['INTERNET','WAKE_LOCK','FOREGROUND_SERVICE','FOREGROUND_SERVICE_MEDIA_PLAYBACK','POST_NOTIFICATIONS','RECEIVE_BOOT_COMPLETED'])
p.Path('android/app/src/main/AndroidManifest.xml').write_text(f'''<manifest xmlns:android="http://schemas.android.com/apk/res/android">{perms}
<application android:label="نور" android:name="${{applicationName}}" android:icon="@drawable/ic_launcher">
<activity android:name="com.ryanheise.audioservice.AudioServiceActivity" android:exported="true" android:launchMode="singleTop" android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode" android:hardwareAccelerated="true" android:windowSoftInputMode="adjustResize">
<intent-filter><action android:name="android.intent.action.MAIN"/><category android:name="android.intent.category.LAUNCHER"/></intent-filter></activity>
<service android:name="com.ryanheise.audioservice.AudioService" android:foregroundServiceType="mediaPlayback" android:exported="true" android:stopWithTask="true">
<intent-filter><action android:name="android.media.browse.MediaBrowserService"/></intent-filter></service>
<receiver android:name="com.ryanheise.audioservice.MediaButtonReceiver" android:exported="true"><intent-filter><action android:name="android.intent.action.MEDIA_BUTTON"/></intent-filter></receiver>
<receiver android:name="{N}ScheduledNotificationReceiver" android:exported="false"/>
<receiver android:name="{N}ScheduledNotificationBootReceiver" android:exported="false"><intent-filter><action android:name="android.intent.action.BOOT_COMPLETED"/><action android:name="android.intent.action.MY_PACKAGE_REPLACED"/></intent-filter></receiver>
<meta-data android:name="flutterEmbedding" android:value="2"/>
</application></manifest>''')
with open('android/app/build.gradle.kts', 'a') as f:
    f.write('''
android {
    compileOptions { isCoreLibraryDesugaringEnabled = true }
    defaultConfig { applicationId = "Com.Noor.Belal"; minSdk = 23 }
    buildTypes { getByName("release") { isMinifyEnabled = false; isShrinkResources = false } }
}
dependencies { coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4") }
''')
