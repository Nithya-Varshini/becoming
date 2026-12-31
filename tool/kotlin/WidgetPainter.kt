package com.becoming.becoming

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.ColorMatrix
import android.graphics.ColorMatrixColorFilter
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.graphics.Typeface
import android.text.TextPaint
import android.text.TextUtils
import org.json.JSONObject
import kotlin.math.min

/**
 * Draws the widget as one picture, with the avatars and the font of the app.
 * lib/features/onboarding/view/widget_picture.dart is the same drawing, for the
 * page that asks to add it.
 */
class WidgetPainter(
    private val context: Context,
    private val belt: String,
    private val look: JSONObject,
    private val day: JSONObject,
) {
    private val text = color(look, "text")

    fun paint(widthDp: Int, heightDp: Int): Bitmap {
        val density = context.resources.displayMetrics.density
        val bitmap = Bitmap.createBitmap(
            (widthDp * density).toInt(),
            (heightDp * density).toInt(),
            Bitmap.Config.ARGB_8888,
        )
        val canvas = Canvas(bitmap)
        canvas.scale(density, density)
        val corner = CORNER.toFloat()
        canvas.drawRoundRect(
            RectF(0f, 0f, widthDp.toFloat(), heightDp.toFloat()),
            corner,
            corner,
            fill(color(look, "ground")),
        )

        // Everything grows with the widget from the size it was drawn at.
        val wide = widthDp > heightDp * 1.5
        val scale = if (wide) {
            min(widthDp / 342f, heightDp / 162f)
        } else {
            min(widthDp / 170f, heightDp / 170f)
        }
        canvas.scale(scale, scale)
        val width = widthDp / scale
        val height = heightDp / scale
        if (wide) wide(canvas, width, height) else small(canvas, width, height)
        return bitmap
    }

    private fun small(canvas: Canvas, width: Float, height: Float) {
        coach(canvas, look.getDouble("small").toFloat(), width - 10, height - 10)
        count(canvas, 16f)
        line(canvas, look.getString("word"), 16f, 64f, 13f, 600, width - 32)
    }

    private fun wide(canvas: Canvas, width: Float, height: Float) {
        coach(canvas, look.getDouble("wide").toFloat(), width - 14, height - 12)
        val end = count(canvas, 20f)
        line(canvas, day.getString("unit"), end + 8, 36f, 15f, 500, width)
        val room = width - 152
        line(canvas, day.getString("title"), 20f, 76f, 17f, 600, room)
        line(canvas, day.getString("line"), 20f, 98f, 15f, 400, room)

        val done = day.getJSONArray("done")
        for (i in 0 until done.length()) {
            val x = 28f + 20 * i
            val y = height - 24
            if (done.getBoolean(i)) {
                canvas.drawCircle(x, y, 8f, fill(color(look, "dot")))
            } else {
                val ring = fill(color(look, "ring"))
                ring.style = Paint.Style.STROKE
                ring.strokeWidth = 2f
                canvas.drawCircle(x, y, 7f, ring)
            }
        }
    }

    /** The flame and the number. Gives back where the number ends. */
    private fun count(canvas: Canvas, left: Float): Float {
        canvas.save()
        canvas.translate(left, 24f)
        canvas.scale(22 / 32f, 22 / 32f)
        canvas.drawPath(flame, fill(color(day, "flame")))
        canvas.drawPath(flameCore, fill(color(day, "core")))
        canvas.restore()
        return line(canvas, day.getInt("count").toString(), left + 30, 36f, 32f, 700, 200f)
    }

    /** One line of text around the height [middle]. */
    private fun line(
        canvas: Canvas,
        words: String,
        left: Float,
        middle: Float,
        size: Float,
        weight: Int,
        room: Float,
    ): Float {
        val paint = TextPaint(Paint.ANTI_ALIAS_FLAG or Paint.SUBPIXEL_TEXT_FLAG)
        paint.typeface = Typeface.createFromAsset(
            context.assets,
            "flutter_assets/assets/fonts/SchibstedGrotesk-$weight.ttf",
        )
        paint.textSize = size
        paint.color = text
        if (size > 20) paint.letterSpacing = -.03f
        val shown = TextUtils.ellipsize(words, paint, room, TextUtils.TruncateAt.END).toString()
        val baseline = middle - (paint.ascent() + paint.descent()) / 2
        canvas.drawText(shown, left, baseline, paint)
        return left + paint.measureText(shown)
    }

    /** The avatar, put together from its parts. See lib/core/avatar/avatar_spec.dart. */
    private fun coach(canvas: Canvas, width: Float, right: Float, bottom: Float) {
        val all = context.assets.open("flutter_assets/assets/avatars/avatars.json")
            .bufferedReader().use { JSONObject(it.readText()) }
        val spec = all.getJSONObject(look.getString("pose"))
        val height = (width * spec.getDouble("height") / spec.getDouble("width")).toFloat()
        val left = right - width
        val top = bottom - height

        fun draw(part: JSONObject?, light: Boolean = false) {
            if (part == null) return
            val picture = context.assets
                .open("flutter_assets/assets/avatars/parts/${part.getString("file")}")
                .use { BitmapFactory.decodeStream(it) } ?: return
            val x = left + part.getDouble("x").toFloat() * width
            val y = top + part.getDouble("y").toFloat() * height
            val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
            if (light) paint.colorFilter = ColorMatrixColorFilter(INVERT)
            canvas.drawBitmap(
                picture,
                null,
                RectF(
                    x,
                    y,
                    x + part.getDouble("w").toFloat() * width,
                    y + part.getDouble("h").toFloat() * height,
                ),
                paint,
            )
            picture.recycle()
        }

        draw(spec.optJSONObject("headband"))
        draw(spec.getJSONObject("base"))
        draw(spec.optJSONObject("belts")?.optJSONObject(belt))
        draw(spec.optJSONObject("arm"))
        val extras = spec.getJSONArray("extras")
        for (i in 0 until extras.length()) {
            val part = extras.getJSONObject(i)
            // The Zs are dark, and can't be seen at night.
            draw(part, light = part.optString("move") == "zed")
        }
    }

    private fun fill(color: Int) = Paint(Paint.ANTI_ALIAS_FLAG).also { it.color = color }

    private fun color(from: JSONObject, name: String) = Color.parseColor(from.getString(name))

    private companion object {
        const val CORNER = 28

        val INVERT = ColorMatrix(
            floatArrayOf(
                -.84f, 0f, 0f, 0f, 234.6f,
                0f, -.84f, 0f, 0f, 234.6f,
                0f, 0f, -.84f, 0f, 234.6f,
                0f, 0f, 0f, 1f, 0f,
            ),
        )

        /** The shapes of lib/core/widgets/flame.dart. */
        val flame = Path().apply {
            moveTo(15.5f, 1.2f)
            rCubicTo(.6f, 6.3f, 11.5f, 10.6f, 11.5f, 21.3f)
            arcTo(RectF(5f, 11.5f, 27f, 33.5f), 0f, 180f)
            rCubicTo(0f, -5.2f, 2.6f, -8.2f, 4.3f, -11.4f)
            rCubicTo(.8f, 2.7f, 1.9f, 4f, 3.7f, 4.7f)
            rCubicTo(-.6f, -5f, .4f, -10.4f, 2.5f, -14.6f)
            close()
        }
        val flameCore = Path().apply {
            moveTo(16.3f, 17.2f)
            rCubicTo(.7f, 3.3f, 5.2f, 5f, 5.2f, 9.9f)
            arcTo(RectF(10.7f, 21.7f, 21.5f, 32.5f), 0f, 180f)
            rCubicTo(0f, -2.9f, 1.5f, -4.5f, 2.5f, -6f)
            rCubicTo(.6f, 1.3f, 1.3f, 1.9f, 2.3f, 2.2f)
            rCubicTo(-.2f, -2.2f, 0f, -4.2f, .8f, -6.1f)
            close()
        }
    }
}
