package com.juanmanzano.nexo

import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity

// FlutterFragmentActivity: local_auth necesita una FragmentActivity para
// mostrar el diálogo de huella o rostro.
class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Sin captura de la app en el selector de apps (Android 13+): ahí se
        // verían las cifras. En versiones anteriores la tapa la app al pasar a
        // segundo plano.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(false)
        }
    }
}
