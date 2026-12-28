package com.bloxstrapbr

import android.app.ActivityManager
import android.content.Context

object OptimizerService {
    fun clearBackground(ctx: Context): String {
        val am = ctx.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        am.killBackgroundProcesses("com.roblox.client")
        return "Processos em segundo plano limpos"
    }
}
