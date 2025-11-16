package com.example.flutter_application_1

import io.flutter.embedding.android.FlutterActivity
import android.os.Bundle
import android.view.WindowManager
import android.content.Intent

class MainActivity: FlutterActivity() {
    private fun clearSecureFlag() {
        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        clearSecureFlag()
    }

    override fun onResume() {
        super.onResume()
        clearSecureFlag()
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        clearSecureFlag()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        clearSecureFlag()
    }
}
