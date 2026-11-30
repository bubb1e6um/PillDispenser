package kg.team2.pill_dispenser

import android.app.Application
import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor

/**
 * Owns the single Flutter engine for the whole process. It is started here,
 * not by the activity, so an alarm or boot broadcast can run Dart code
 * without any window.
 */
class App : Application() {
    override fun onCreate() {
        super.onCreate()
        engine(this)
    }

    companion object {
        private const val ENGINE_ID = "main"

        fun engine(context: Context): FlutterEngine {
            val cache = FlutterEngineCache.getInstance()
            cache.get(ENGINE_ID)?.let { return it }
            val engine = FlutterEngine(context.applicationContext)
            BackgroundChannel.attach(context.applicationContext, engine)
            engine.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint.createDefault())
            cache.put(ENGINE_ID, engine)
            return engine
        }
    }
}
