package io.github.chrbayer.turn_frame_app

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.os.Handler
import android.os.Looper
import io.flutter.FlutterInjector
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.IOException
import kotlin.concurrent.thread

/**
 * Plays pieces over and over without the pause that MediaPlayer makes each time it starts over: the whole piece is
 * decoded into the memory of the audio system, which then goes round by itself. Several can be heard at once.
 */
class Music(private val context: Context) : MethodChannel.MethodCallHandler {
    private class Loop(val track: AudioTrack, val frames: Int)

    private val loops = HashMap<String, Loop>()
    private val volumes = HashMap<String, Float>()
    private val playing = HashSet<String>()
    private var released = false

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "busy" -> {
                val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
                return result.success(audio.isMusicActive)
            }
            "play" -> return play(call.argument("asset")!!, result)
            "pause" -> playing.forEach { loops[it]?.track?.pause() }
            "resume" -> playing.forEach { loops[it]?.track?.play() }
            "stop" -> {
                val asset = call.argument<String>("asset")!!
                playing.remove(asset)
                loops[asset]?.track?.stop()
            }
            "volume" -> {
                val asset = call.argument<String>("asset")!!
                val volume = call.argument<Double>("volume")!!.toFloat()
                volumes[asset] = volume
                loops[asset]?.track?.setVolume(volume)
            }
            else -> return result.notImplemented()
        }
        result.success(null)
    }

    fun release() {
        released = true
        loops.values.forEach { it.track.release() }
        loops.clear()
        playing.clear()
    }

    /** Plays [asset] from the beginning. There are only a few, so each is loaded once and kept. */
    private fun play(asset: String, result: MethodChannel.Result) {
        if (loops.containsKey(asset)) return start(asset, result)
        val main = Handler(Looper.getMainLooper())
        thread(name = "music") {
            try {
                val sound = decode(asset)
                val loaded = open(sound)
                main.post {
                    if (released) {
                        loaded.release()
                        return@post result.success(null)
                    }
                    loops[asset] = Loop(loaded, sound.frames)
                    start(asset, result)
                }
            } catch (e: Exception) {
                // Decoders and sound cards fail in many ways.
                main.post { result.error("music", e.toString(), null) }
            }
        }
    }

    private fun start(asset: String, result: MethodChannel.Result) {
        val (track, frames) = loops[asset]!!.let { it.track to it.frames }
        try {
            track.stop()
            track.reloadStaticData()
            track.setLoopPoints(0, frames, -1)
            track.setVolume(volumes[asset] ?: 1f)
            track.play()
            playing.add(asset)
            result.success(null)
        } catch (e: IllegalStateException) {
            result.error("music", e.toString(), null)
        }
    }

    class Sound(val data: ByteArray, val rate: Int, val channels: Int) {
        val frames get() = data.size / (2 * channels)
    }

    private fun open(sound: Sound): AudioTrack {
        val track = AudioTrack(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_GAME)
                .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                .build(),
            AudioFormat.Builder()
                .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                .setSampleRate(sound.rate)
                .setChannelMask(if (sound.channels == 1) AudioFormat.CHANNEL_OUT_MONO else AudioFormat.CHANNEL_OUT_STEREO)
                .build(),
            sound.data.size,
            AudioTrack.MODE_STATIC,
            AudioManager.AUDIO_SESSION_ID_GENERATE,
        )
        if (track.write(sound.data, 0, sound.data.size) != sound.data.size) {
            track.release()
            throw IOException("No memory for the music")
        }
        return track
    }

    fun decode(asset: String): Sound {
        val extractor = MediaExtractor()
        var codec: MediaCodec? = null
        try {
            val key = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(asset)
            context.assets.openFd(key).use { extractor.setDataSource(it.fileDescriptor, it.startOffset, it.length) }
            val format = extractor.getTrackFormat(0)
            extractor.selectTrack(0)
            codec = MediaCodec.createDecoderByType(format.getString(MediaFormat.KEY_MIME)!!)
            codec.configure(format, null, null, 0)
            codec.start()
            val out = ByteArrayOutputStream()
            val info = MediaCodec.BufferInfo()
            var fed = false
            while (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM == 0) {
                if (!fed) {
                    val i = codec.dequeueInputBuffer(WAIT)
                    if (i >= 0) {
                        val size = extractor.readSampleData(codec.getInputBuffer(i)!!, 0)
                        fed = size < 0
                        if (fed) {
                            codec.queueInputBuffer(i, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                        } else {
                            codec.queueInputBuffer(i, 0, size, extractor.sampleTime, 0)
                            extractor.advance()
                        }
                    }
                }
                val o = codec.dequeueOutputBuffer(info, WAIT)
                if (o < 0) continue
                val part = ByteArray(info.size)
                codec.getOutputBuffer(o)!!.apply { position(info.offset) }.get(part)
                out.write(part)
                codec.releaseOutputBuffer(o, false)
            }
            val rate = format.getInteger(MediaFormat.KEY_SAMPLE_RATE)
            val channels = format.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
            // Some decoders fill up the last block, which would be heard as a gap.
            val frames = (format.getLong(MediaFormat.KEY_DURATION) * rate + 500_000) / 1_000_000
            val size = minOf(out.size().toLong(), frames * channels * 2).toInt()
            if (size == 0) throw IOException("No music in $asset")
            return Sound(out.toByteArray().copyOf(size), rate, channels)
        } finally {
            codec?.release()
            extractor.release()
        }
    }

    private companion object {
        const val WAIT = 10_000L
    }
}
