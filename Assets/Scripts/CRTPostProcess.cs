using System;
using UnityEngine;
using UnityEngine.Rendering.PostProcessing;

namespace UnityLibrary.PostProcessing
{
    [Serializable]
    [PostProcess(typeof(CRTPostProcessRenderer), PostProcessEvent.AfterStack, "Custom/CRT")]
    public sealed class CRTPostProcess : PostProcessEffectSettings
    {
        public FloatParameter hardScan = new FloatParameter { value = -8f };
        public FloatParameter hardPix = new FloatParameter { value = -3f };
        public FloatParameter warpX = new FloatParameter { value = 0.03125f };
        public FloatParameter warpY = new FloatParameter { value = 0.041666667f };
        public FloatParameter maskDark = new FloatParameter { value = 0.5f };
        public FloatParameter maskLight = new FloatParameter { value = 1.5f };
        public FloatParameter resolutionDivisor = new FloatParameter { value = 6f };

        public override bool IsEnabledAndSupported(PostProcessRenderContext context)
            => enabled.value;
    }

    public sealed class CRTPostProcessRenderer : PostProcessEffectRenderer<CRTPostProcess>
    {
        static readonly int HardScanId = Shader.PropertyToID("_HardScan");
        static readonly int HardPixId = Shader.PropertyToID("_HardPix");
        static readonly int WarpXId = Shader.PropertyToID("_WarpX");
        static readonly int WarpYId = Shader.PropertyToID("_WarpY");
        static readonly int MaskDarkId = Shader.PropertyToID("_MaskDark");
        static readonly int MaskLightId = Shader.PropertyToID("_MaskLight");
        static readonly int ResolutionDivisorId = Shader.PropertyToID("_ResolutionDivisor");

        public override void Render(PostProcessRenderContext context)
        {
            var shader = Shader.Find("Hidden/Custom/CRT");
            if (shader == null)
            {
                context.command.BlitFullscreenTriangle(context.source, context.destination);
                return;
            }

            var sheet = context.propertySheets.Get(shader);

            sheet.properties.SetFloat(HardScanId, settings.hardScan.value);
            sheet.properties.SetFloat(HardPixId, settings.hardPix.value);
            sheet.properties.SetFloat(WarpXId, settings.warpX.value);
            sheet.properties.SetFloat(WarpYId, settings.warpY.value);
            sheet.properties.SetFloat(MaskDarkId, settings.maskDark.value);
            sheet.properties.SetFloat(MaskLightId, settings.maskLight.value);
            sheet.properties.SetFloat(ResolutionDivisorId, settings.resolutionDivisor.value);

            context.command.BlitFullscreenTriangle(context.source, context.destination, sheet, 0);
        }
    }
}
