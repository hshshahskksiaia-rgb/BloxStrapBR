package com.bloxstrapbr

object Presets {
    val performance = linkedMapOf(
        "DFIntTaskSchedulerTargetFps" to "120",
        "FFlagDisablePostFx" to "True",
        "FFlagDisableShadows" to "True",
        "FFlagRenderNoLowFrmMode" to "True",
        "FIntRenderShadowIntensity" to "0",
        "DFFlagTextureQualityOverrideEnabled" to "True",
        "DFIntTextureQualityOverride" to "1",
        "FFlagDebugSkyGray" to "True",
        "FFlagDisableTerrainTextures" to "True"
    )
    val unbannable = linkedMapOf(
        "FFlagDebugSkyGray" to "True",
        "FFlagDisablePostFx" to "True",
        "DFIntTaskSchedulerTargetFps" to "60"
    )
    val lowEnd = linkedMapOf(
        "DFIntTaskSchedulerTargetFps" to "45",
        "FFlagDisablePostFx" to "True",
        "FFlagDisableShadows" to "True",
        "DFIntTextureQualityOverride" to "1",
        "FFlagDisableTerrainTextures" to "True",
        "FIntRenderShadowIntensity" to "0"
    )
    val all = mapOf(
        "Performance" to performance,
        "Unbannable" to unbannable,
        "Low-End" to lowEnd
    )
}
