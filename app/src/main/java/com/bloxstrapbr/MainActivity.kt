package com.bloxstrapbr

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent { App() }
    }
}

@Composable
fun App() {
    val ctx = LocalContext.current
    var preset by remember { mutableStateOf("Performance") }
    var log by remember { mutableStateOf("Pronto") }
    var shizukuOk by remember { mutableStateOf(ShizukuHelper.hasPermission()) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(Color(0xFF0F0F14))
            .padding(16.dp)
            .verticalScroll(rememberScrollState())
    ) {
        Text("BloxStrapBR", color = Color(0xFF7C4DFF), fontSize = 26.sp, fontWeight = FontWeight.Bold)
        Text(
            "Shizuku: ${if (shizukuOk) "OK" else "Sem permissão"}",
            color = if (shizukuOk) Color(0xFF00E676) else Color(0xFFFF5252)
        )

        Spacer(Modifier.height(16.dp))
        Button(onClick = { ShizukuHelper.requestPermission() }) { Text("Pedir Shizuku") }
        Spacer(Modifier.height(8.dp))
        Button(onClick = { shizukuOk = ShizukuHelper.hasPermission() }) { Text("Verificar") }

        Spacer(Modifier.height(20.dp))
        Presets.all.keys.forEach { key ->
            val sel = key == preset
            Card(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(vertical = 4.dp)
                    .clickable { preset = key },
                shape = RoundedCornerShape(10.dp),
                colors = CardDefaults.cardColors(
                    containerColor = if (sel) Color(0xFF2A1F4D) else Color(0xFF1A1A22)
                )
            ) {
                Text(
                    text = key,
                    modifier = Modifier.padding(12.dp),
                    color = Color.White,
                    fontWeight = FontWeight.SemiBold
                )
            }
        }

        Spacer(Modifier.height(16.dp))
        Button(
            onClick = { log = "JSON gerado: ${FastFlagsManager.save(ctx, preset).absolutePath}" },
            modifier = Modifier.fillMaxWidth(),
            colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF7C4DFF))
        ) { Text("Gerar JSON") }

        Spacer(Modifier.height(8.dp))
        Button(
            onClick = { log = ShizukuHelper.pushFlags(ctx) },
            modifier = Modifier.fillMaxWidth(),
            colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF00BFA5))
        ) { Text("Aplicar via Shizuku") }

        Spacer(Modifier.height(8.dp))
        Button(
            onClick = { log = OptimizerService.clearBackground(ctx) },
            modifier = Modifier.fillMaxWidth(),
            colors = ButtonDefaults.buttonColors(containerColor = Color(0xFFD50000))
        ) { Text("Limpar RAM") }

        Spacer(Modifier.height(16.dp))
        Text(log, color = Color(0xFF00E5FF), fontSize = 13.sp)
    }
}
