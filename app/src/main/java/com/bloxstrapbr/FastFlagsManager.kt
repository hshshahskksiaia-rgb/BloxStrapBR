package com.bloxstrapbr

import android.content.Context
import org.json.JSONObject
import java.io.File

object FastFlagsManager {
    fun buildJson(map: Map<String, String>): String {
        val obj = JSONObject()
        map.forEach { (k, v) -> obj.put(k, v) }
        return obj.toString(2)
    }
    fun save(ctx: Context, preset: String): File {
        val map = Presets.all[preset] ?: Presets.performance
        val file = File(ctx.filesDir, "ClientAppSettings.json")
        file.writeText(buildJson(map))
        return file
    }
}
