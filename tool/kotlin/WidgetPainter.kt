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
import android.graphics.PorterDuff
import android.graphics.PorterDuffXfermode
import android.graphics.RectF
import android.graphics.Typeface
import android.text.TextPaint
import org.json.JSONObject
import kotlin.math.min
import kotlin.math.sqrt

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
    private val word: String,
) {
    private val text = color(look, "text")

    /**
     * The flame and the number in one row, the words below, and the coach as
     * large as fits, standing on the bottom edge. Works for every size.
     */
    fun paint(widthDp: Int, heightDp: Int): Bitmap {
        val density = context.resources.displayMetrics.density
        // Android refuses pictures that are too large.
        val scale = min(density, sqrt(MOST_PIXELS / (widthDp * heightDp)))
        val bitmap = Bitmap.createBitmap(
            (widthDp * scale).toInt(),
            (heightDp * scale).toInt(),
            Bitmap.Config.ARGB_8888,
        )
        val canvas = Canvas(bitmap)
        val w = bitmap.width.toFloat()
        val h = bitmap.height.toFloat()
        val side = min(w, h)
        // The words get more room when it is higher than wide.
        val more = (h / w).coerceIn(1f, 1.6f) - 1

        // The row: the flame and the number.
        val number = day.getString("count")
        val digits = paint(side * (.21f + .17f * more), 700)
        digits.letterSpacing = -.03f
        val room = w - side * .14f
        shrink(digits, number, room, beside = .84f)
        val flameHigh = digits.textSize * .9f
        val flameWide = flameHigh * 27 / 37
        val gap = digits.textSize * .18f
        val words = paint(side * (.09f + .045f * more), 600)
        shrink(words, word, room)
        val rowHigh = flameHigh
        val space = side * .035f
        val headHigh = rowHigh + space + words.textSize

        // The coach.
        val parts = if (look.has("picture")) picture() else coach()
        val shown = parts.high * (1 - look.getDouble("sink").toFloat())
        val part = look.getDouble("part").toFloat()
        // The same for every coach, so the number stays where it is.
        val top = side * (.09f + .12f * more)
        val coachWide = min((h - top - headHigh - side * .05f) / shown, w / part)
        val coachTop = h - coachWide * shown
        val coachLeft = w / 2 - coachWide * look.getDouble("middle").toFloat()

        canvas.drawColor(color(look, "ground"))
        if (look.getBoolean("night")) sky(canvas, w, side)
        canvas.save()
        canvas.translate(0f, h - side)
        canvas.scale(w / 170, side / 170)
        canvas.drawPath(hill, fill(color(look, "hill")))
        canvas.restore()
        parts.draw(canvas, coachLeft, coachTop, coachWide)

        val left = (w - flameWide - gap - digits.measureText(number)) / 2
        flame(canvas, left, top, flameHigh)
        middle(canvas, number, digits, left + flameWide + gap, top + rowHigh / 2)
        middle(
            canvas,
            word,
            words,
            (w - words.measureText(word)) / 2,
            top + rowHigh + space + words.textSize / 2,
        )

        // Everything outside the round corners goes.
        val corners = Path().apply {
            addRoundRect(RectF(0f, 0f, w, h), side * .18f, side * .18f, Path.Direction.CW)
            fillType = Path.FillType.INVERSE_WINDING
        }
        val clear = fill(Color.BLACK)
        clear.xfermode = PorterDuffXfermode(PorterDuff.Mode.CLEAR)
        canvas.drawPath(corners, clear)
        return bitmap
    }

    /** Makes the letters smaller until they fit, with a flame [beside] them. */
    private fun shrink(paint: Paint, words: String, room: Float, beside: Float = 0f) {
        val wide = paint.measureText(words) + paint.textSize * beside
        if (wide > room) paint.textSize *= room / wide
    }

    private fun sky(canvas: Canvas, w: Float, side: Float) {
        val star = fill(MILK)
        for ((x, y, r) in STARS) canvas.drawCircle(w * x, side * y, side * r, star)
        canvas.save()
        canvas.translate(w * .08f, side * .08f)
        canvas.scale(side / 400, side / 400)
        canvas.translate(-275f, -72f)
        canvas.drawPath(moon, fill(YELLOW))
        canvas.restore()
    }

    /** One picture of the coach, with its place when he is 1 wide. */
    private class Piece(val picture: Bitmap, val at: RectF, val light: Boolean = false)

    private class Coach(val high: Float, val pieces: List<Piece>) {
        fun draw(canvas: Canvas, left: Float, top: Float, wide: Float) {
            for (piece in pieces) {
                val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
                if (piece.light) paint.colorFilter = ColorMatrixColorFilter(INVERT)
                val at = RectF(
                    left + piece.at.left * wide,
                    top + piece.at.top * wide,
                    left + piece.at.right * wide,
                    top + piece.at.bottom * wide,
                )
                canvas.drawBitmap(piece.picture, null, at, paint)
                piece.picture.recycle()
            }
        }
    }

    private fun load(file: String): Bitmap =
        context.assets.open("flutter_assets/assets/$file")
            .use { BitmapFactory.decodeStream(it) }

    private fun picture(): Coach {
        val picture = load(look.getString("picture").removePrefix("assets/"))
        val high = picture.height.toFloat() / picture.width
        return Coach(high, listOf(Piece(picture, RectF(0f, 0f, 1f, high))))
    }

    /** Its own colours on every background, with a dark edge. */
    private fun flame(canvas: Canvas, left: Float, top: Float, height: Float) {
        canvas.save()
        canvas.translate(left, top)
        canvas.scale(height / 37, height / 37)
        canvas.translate(0f, 1f)
        val edge = fill(EDGE)
        edge.style = Paint.Style.STROKE
        edge.strokeWidth = 2f
        edge.strokeJoin = Paint.Join.ROUND
        canvas.drawPath(flame, fill(color(day, "flame")))
        canvas.drawPath(flame, edge)
        canvas.drawPath(flameCore, fill(color(day, "core")))
        canvas.restore()
    }

    private fun paint(size: Float, weight: Int) =
        TextPaint(Paint.ANTI_ALIAS_FLAG or Paint.SUBPIXEL_TEXT_FLAG).also {
            it.typeface = Typeface.createFromAsset(
                context.assets,
                "flutter_assets/assets/fonts/SchibstedGrotesk-$weight.ttf",
            )
            it.textSize = size
            it.color = text
        }

    /** One line of text around the height [y]. */
    private fun middle(canvas: Canvas, words: String, paint: Paint, left: Float, y: Float) =
        canvas.drawText(words, left, y - (paint.ascent() + paint.descent()) / 2, paint)

    /** The avatar, put together from its parts. See lib/core/avatar/avatar_spec.dart. */
    private fun coach(): Coach {
        val all = context.assets.open("flutter_assets/assets/avatars/avatars.json")
            .bufferedReader().use { JSONObject(it.readText()) }
        val spec = all.getJSONObject(look.getString("pose"))
        val high = (spec.getDouble("height") / spec.getDouble("width")).toFloat()
        val pieces = mutableListOf<Piece>()

        fun add(part: JSONObject?, light: Boolean = false) {
            if (part == null) return
            fun of(name: String) = part.getDouble(name).toFloat()
            pieces += Piece(
                load("avatars/parts/${part.getString("file")}"),
                RectF(of("x"), of("y") * high, of("x") + of("w"), (of("y") + of("h")) * high),
                light,
            )
        }

        add(spec.optJSONObject("headband"))
        add(spec.getJSONObject("base"))
        add(spec.optJSONObject("belts")?.optJSONObject(belt))
        add(spec.optJSONObject("arm"))
        val extras = spec.getJSONArray("extras")
        for (i in 0 until extras.length()) {
            val part = extras.getJSONObject(i)
            // The Zs are dark, and can't be seen at night.
            add(part, light = part.optString("move") == "zed")
        }
        return Coach(high, pieces)
    }

    private fun fill(color: Int) = Paint(Paint.ANTI_ALIAS_FLAG).also { it.color = color }

    private fun color(from: JSONObject, name: String) = Color.parseColor(from.getString(name))

    private companion object {
        const val MOST_PIXELS = 1_000_000f

        /** x, y and size. */
        val STARS = listOf(
            Triple(.9f, .1f, .012f),
            Triple(.8f, .38f, .009f),
            Triple(.93f, .46f, .009f),
            Triple(.09f, .42f, .009f),
        )
        val YELLOW = Color.parseColor("#F7CD52")
        val MILK = Color.parseColor("#F6EFE2")

        /** Around the flame, so that it can be seen on every colour. */
        val EDGE = Color.parseColor("#2A211B")

        /** 170 wide and high. */
        val hill = Path().apply {
            moveTo(0f, 131f)
            cubicTo(38f, 113f, 75f, 116f, 102f, 123f)
            rCubicTo(27f, 7f, 49f, 4f, 68f, -5f)
            lineTo(170f, 170f)
            lineTo(0f, 170f)
            close()
        }

        /** The moon of lib/features/home/view/today_scene.dart. */
        val moon = Path().apply {
            val whole = Path().apply { addCircle(299.23f, 96.42f, 24f, Path.Direction.CW) }
            val dark = Path().apply { addCircle(308f, 88.5f, 19f, Path.Direction.CW) }
            op(whole, dark, Path.Op.DIFFERENCE)
        }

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
