param([int]$X,[int]$Y,[int]$W,[int]$H,[string]$OutputPath)
$ErrorActionPreference = 'Stop'
try {
    Add-Type -AssemblyName System.Drawing, System.Runtime.WindowsRuntime
    $null = [Windows.Media.Ocr.OcrEngine, Windows.Foundation, ContentType = WindowsRuntime]
    $null = [Windows.Media.Ocr.OcrResult, Windows.Foundation, ContentType = WindowsRuntime]
    $null = [Windows.Foundation.IAsyncOperation`1, Windows.Foundation, ContentType = WindowsRuntime]
    $null = [Windows.Graphics.Imaging.SoftwareBitmap, Windows.Foundation, ContentType = WindowsRuntime]
    $null = [Windows.Graphics.Imaging.BitmapDecoder, Windows.Foundation, ContentType = WindowsRuntime]
    $getAwaiter = [WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
        $_.Name -eq 'GetAwaiter' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
    } | Select-Object -First 1
    function AwaitResult($AsyncTask, $ResultType) {
        $awaiter = $script:getAwaiter.MakeGenericMethod($ResultType).Invoke($null, @($AsyncTask))
        return $awaiter.GetResult()
    }
    $engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()
    if ($null -eq $engine) { throw 'No Windows OCR language is installed.' }
    $bitmap = [System.Drawing.Bitmap]::new($W, $H)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.CopyFromScreen($X, $Y, 0, 0, [System.Drawing.Size]::new($W, $H))
    $memory = [System.IO.MemoryStream]::new()
    $bitmap.Save($memory, [System.Drawing.Imaging.ImageFormat]::Bmp)
    $memory.Position = 0
    $random = [System.IO.WindowsRuntimeStreamExtensions]::AsRandomAccessStream($memory)
    $decoder = AwaitResult ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($random)) ([Windows.Graphics.Imaging.BitmapDecoder])
    $softwareBitmap = AwaitResult ($decoder.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])
    $result = AwaitResult ($engine.RecognizeAsync($softwareBitmap)) ([Windows.Media.Ocr.OcrResult])
    $recognized = (($result.Lines | ForEach-Object { $_.Text }) -join "`n")
    Set-Content -LiteralPath $OutputPath -Value $recognized -Encoding UTF8
    $graphics.Dispose(); $bitmap.Dispose(); $memory.Dispose(); $random.Dispose()
} catch {
    Set-Content -LiteralPath $OutputPath -Value ('OCR_ERROR: ' + $_.Exception.Message) -Encoding UTF8
}
