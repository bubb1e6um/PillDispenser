package kg.team2.pill_dispenser

import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

/**
 * Uses the engine owned by [App], so Dart code (reminders, Bluetooth link)
 * keeps running after the window is closed or swiped away.
 */
class MainActivity : FlutterActivity() {
    override fun provideFlutterEngine(context: Context): FlutterEngine = App.engine(context)

    override fun shouldDestroyEngineWithHost(): Boolean = false
}
