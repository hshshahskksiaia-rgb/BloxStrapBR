package com.bloxstrapbr

import android.content.Context
import rikka.shizuku.Shizuku
import java.io.File

object ShizukuHelper {
    const val REQUEST_CODE = 1001

    fun available(): Boolean = runCatching { Shizuku.pingBinder() }.getOrDefault(false)
    fun hasPermission(): Boolean = available() &&
            Shizuku.checkSelfPermission() == android.content.pm.PackageManager.PERMISSION_GRANTED

    fun requestPermission() {
        if (available() && !hasPermission()) Shizuku.requestPermission(REQUEST_CODE)
    }

    fun pushFlags(ctx: Context): String {
        if (!hasPermission()) return "Shizuku sem permissão"
        val src = File(ctx.filesDir, "ClientAppSettings.json")
        if (!src.exists()) return "Gere o JSON primeiro"
        val cmd = "cp '${src.absolutePath}' /data/local/tmp/ClientAppSettings.json && chmod 644 /data/local/tmp/ClientAppSettings.json"
        val p = Shizuku.newProcess(arrayOf("sh", "-c", cmd), null, null)
        val code = p.waitFor()
        return if (code == 0) "Flags aplicadas" else "Erro: ${p.errorStream.bufferedReader().readText()}"
    }
}
