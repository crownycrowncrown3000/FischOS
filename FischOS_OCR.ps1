param(
    [int]$X,
    [int]$Y,
    [ValidateRange(80, 16384)][int]$W,
    [ValidateRange(35, 16384)][int]$H,
    [Parameter(Mandatory = $true)][ValidateNotNullOrEmpty()][string]$OutputPath
)

$ErrorActionPreference = 'Stop'
$bitmap = $null
$graphics = $null
$memory = $null
$random = $null
$exitCode = 0

try {
    Add-Type -AssemblyName System.Drawing, System.Runtime.WindowsRuntime
    $null = [Windows.Media.Ocr.OcrEngine, Windows.Foundation, ContentType = WindowsRuntime]
    $null = [Windows.Media.Ocr.OcrResult, Windows.Foundation, ContentType = WindowsRuntime]
    $null = [Windows.Graphics.Imaging.SoftwareBitmap, Windows.Foundation, ContentType = WindowsRuntime]
    $null = [Windows.Graphics.Imaging.BitmapDecoder, Windows.Foundation, ContentType = WindowsRuntime]

    $script:asTask = [System.WindowsRuntimeSystemExtensions]::GetMethods() |
        Where-Object {
            $_.Name -eq 'AsTask' -and $_.IsGenericMethod -and
            $_.GetParameters().Count -eq 1 -and
            $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
        } | Select-Object -First 1
    if ($null -eq $script:asTask) { throw 'Could not initialize the Windows Runtime async bridge.' }

    function Await-WinRtResult {
        param([Parameter(Mandatory = $true)]$Operation, [Parameter(Mandatory = $true)][Type]$ResultType)
        $method = $script:asTask.MakeGenericMethod($ResultType)
        $task = $method.Invoke($null, @($Operation))
        return $task.GetAwaiter().GetResult()
    }

    $engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()
    if ($null -eq $engine) { throw 'No Windows OCR language is installed for the current user.' }
    $bitmap = [System.Drawing.Bitmap]::new($W, $H)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.CopyFromScreen($X, $Y, 0, 0, [System.Drawing.Size]::new($W, $H))
    $memory = [System.IO.MemoryStream]::new()
    $bitmap.Save($memory, [System.Drawing.Imaging.ImageFormat]::Bmp)
    $memory.Position = 0
    $random = [System.IO.WindowsRuntimeStreamExtensions]::AsRandomAccessStream($memory)
    $decoder = Await-WinRtResult ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($random)) ([Windows.Graphics.Imaging.BitmapDecoder])
    $softwareBitmap = Await-WinRtResult ($decoder.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])
    $result = Await-WinRtResult ($engine.RecognizeAsync($softwareBitmap)) ([Windows.Media.Ocr.OcrResult])
    $recognized = (($result.Lines | ForEach-Object { $_.Text }) -join [Environment]::NewLine)
    [System.IO.File]::WriteAllText($OutputPath, $recognized, [System.Text.UTF8Encoding]::new($false))
} catch {
    try { [System.IO.File]::WriteAllText($OutputPath, ('OCR_ERROR: ' + $_.Exception.Message), [System.Text.UTF8Encoding]::new($false)) }
    catch { Write-Error $_; $exitCode = 1 }
    if ($exitCode -eq 0) { $exitCode = 1 }
} finally {
    foreach ($resource in @($random, $memory, $graphics, $bitmap)) {
        if ($null -ne $resource) { try { $resource.Dispose() } catch {} }
    }
}

exit $exitCode
