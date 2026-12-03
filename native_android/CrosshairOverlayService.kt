package com.example.zayon

import android.app.Service
import android.content.Context
import android.content.Intent
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.PixelFormat
import android.os.Build
import android.os.IBinder
import android.view.Gravity
import android.view.View
import android.view.WindowManager

class CrosshairOverlayService : Service() {
    private var windowManager: WindowManager? = null
    private var crosshairView: CrosshairView? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val color = intent?.getIntExtra("color", 0xFF00E5FF.toInt()) ?: 0xFF00E5FF.toInt()
        val sizeDp = intent?.getFloatExtra("size", 24f) ?: 24f
        val style = intent?.getIntExtra("style", 0) ?: 0

        removeView()
        windowManager = getSystemService(Context.WINDOW_SERVICE) as WindowManager
        val density = resources.displayMetrics.density
        val sizePx = (sizeDp * density).toInt().coerceAtLeast(24)

        crosshairView = CrosshairView(this, color, style)

        val layoutType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

        val params = WindowManager.LayoutParams(
            sizePx,
            sizePx,
            layoutType,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.CENTER
        }

        windowManager?.addView(crosshairView, params)
        return START_NOT_STICKY
    }

    private fun removeView() {
        crosshairView?.let {
            try {
                windowManager?.removeView(it)
            } catch (_: Exception) {
            }
        }
        crosshairView = null
    }

    override fun onDestroy() {
        removeView()
        super.onDestroy()
    }

    private class CrosshairView(
        context: Context,
        private val crosshairColor: Int,
        private val style: Int
    ) : View(context) {
        private val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = crosshairColor
            strokeWidth = 4f
            style = Paint.Style.STROKE
        }

        override fun onDraw(canvas: Canvas) {
            super.onDraw(canvas)
            val cx = width / 2f
            val cy = height / 2f
            val r = (width.coerceAtMost(height) / 2f) - 4f

            when (style) {
                0 -> {
                    canvas.drawLine(cx - r, cy, cx + r, cy, paint)
                    canvas.drawLine(cx, cy - r, cx, cy + r, paint)
                }
                1 -> {
                    paint.style = Paint.Style.FILL
                    canvas.drawCircle(cx, cy, r * 0.35f, paint)
                }
                2 -> {
                    canvas.drawCircle(cx, cy, r * 0.8f, paint)
                    paint.style = Paint.Style.FILL
                    canvas.drawCircle(cx, cy, 3.5f, paint)
                }
            }
        }
    }
}
