package com.bloxstrapbr

import android.content.Context
import rikka.shizuku.Shizuku
import java.io.File

object ShizukuHelper {
    const val REQUEST_CODE = 1001

    fun available(): Boolean = runCatching { Shizuku.pingBinder() }.getOrDefault(false)

    fun hasPermission(): Boolean {
        if (!available()) return false
        return runCatching {
            Shizuku.checkSelfPermission() == android.content.pm.PackageManager.PERMISSION_GRANTED
        }.getOrDefault(false)
    }

    fun requestPermission() {
        if (available() && !hasPermission()) {
            runCatching { Shizuku.requestPermission(REQUEST_CODE) }
        }
    }

    fun pushFlags(ctx: Context): String {
        val src = File(ctx.filesDir, "ClientAppSettings.json")
        if (!src.exists()) return "Gere o JSON primeiro"

        val target = File("/data/local/tmp/ClientAppSettings.json")
        return try {
            // Tenta copiar diretamente primeiro (alguns aparelhos permitem)
            src.copyTo(target, overwrite = true)
            "Flags aplicadas diretamente em ${target.absolutePath}"
        } catch (e: Exception) {
            // Se falhar, tenta usar o comando shell padrão
            try {
                val process = ProcessBuilder(
                    "sh", "-c",
                    "cp '${src.absolutePath}' '${target.absolutePath}' && chmod 644 '${target.absolutePath}'"
                ).redirectErrorStream(true).start()
                val output = process.inputStream.bufferedReader().readText()
                val code = process.waitFor()
                if (code == 0) "Flags aplicadas via shell" else "Erro shell: $output"
            } catch (e2: Exception) {
                "Erro ao aplicar: ${e2.message}"
            }
        }
    }
}
