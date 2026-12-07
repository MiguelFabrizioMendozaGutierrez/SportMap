Add-Type -AssemblyName System.Drawing

$projectRoot = Split-Path -Parent $PSScriptRoot
$assetDirectory = Join-Path $projectRoot 'assets\brand'
New-Item -ItemType Directory -Path $assetDirectory -Force | Out-Null

function New-SportMapIcon([int]$size, [string]$destination) {
    $bitmap = [System.Drawing.Bitmap]::new($size, $size)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    $graphics.ScaleTransform($size / 1024.0, $size / 1024.0)

    $dark = [System.Drawing.ColorTranslator]::FromHtml('#121714')
    $surface = [System.Drawing.ColorTranslator]::FromHtml('#202A23')
    $lime = [System.Drawing.ColorTranslator]::FromHtml('#B9F567')
    $white = [System.Drawing.ColorTranslator]::FromHtml('#F5F7F5')
    $graphics.Clear($dark)

    $field = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $field.AddArc(157, 206, 710, 610, 44, 92)
    $field.AddArc(157, 206, 710, 610, 136, 88)
    $field.AddArc(157, 206, 710, 610, 224, 92)
    $field.AddArc(157, 206, 710, 610, 316, 88)
    $field.CloseFigure()
    $graphics.FillPath([System.Drawing.SolidBrush]::new($surface), $field)

    $courtPen = [System.Drawing.Pen]::new($lime, 36)
    $courtPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $graphics.DrawPath($courtPen, $field)
    $linePen = [System.Drawing.Pen]::new($white, 18)
    $graphics.DrawLine($linePen, 512, 235, 512, 790)
    $graphics.DrawEllipse($linePen, 395, 390, 234, 234)

    $routePen = [System.Drawing.Pen]::new($lime, 78)
    $routePen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $routePen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $routePen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $route = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $route.AddBezier(220, 750, 345, 650, 380, 398, 514, 520)
    $route.AddBezier(514, 520, 647, 642, 692, 390, 795, 285)
    $graphics.DrawPath($routePen, $route)
    $graphics.FillEllipse([System.Drawing.SolidBrush]::new($dark), 738, 228, 113, 113)
    $graphics.DrawEllipse([System.Drawing.Pen]::new($lime, 28), 738, 228, 113, 113)

    $bitmap.Save($destination, [System.Drawing.Imaging.ImageFormat]::Png)
    $route.Dispose()
    $routePen.Dispose()
    $linePen.Dispose()
    $courtPen.Dispose()
    $field.Dispose()
    $graphics.Dispose()
    $bitmap.Dispose()
}

New-SportMapIcon 1024 (Join-Path $assetDirectory 'sportmap_icon.png')
$densities = @{ 'mdpi' = 48; 'hdpi' = 72; 'xhdpi' = 96; 'xxhdpi' = 144; 'xxxhdpi' = 192 }
foreach ($density in $densities.Keys) {
    $path = Join-Path $projectRoot "android\app\src\main\res\mipmap-$density\ic_launcher.png"
    New-SportMapIcon $densities[$density] $path
}
