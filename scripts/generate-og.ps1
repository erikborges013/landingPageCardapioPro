Add-Type -AssemblyName System.Drawing

$bitmap = [System.Drawing.Bitmap]::new(1200, 630)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

function Color([string]$hex) {
  return [System.Drawing.ColorTranslator]::FromHtml($hex)
}

function RoundedRect([int]$x, [int]$y, [int]$width, [int]$height, [int]$radius) {
  $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
  $diameter = $radius * 2
  $path.AddArc($x, $y, $diameter, $diameter, 180, 90)
  $path.AddArc($x + $width - $diameter, $y, $diameter, $diameter, 270, 90)
  $path.AddArc($x + $width - $diameter, $y + $height - $diameter, $diameter, $diameter, 0, 90)
  $path.AddArc($x, $y + $height - $diameter, $diameter, $diameter, 90, 90)
  $path.CloseFigure()
  return $path
}

function DrawText([string]$value, [int]$size, [string]$color, [int]$x, [int]$y, [string]$weight = "Regular") {
  $style = if ($weight -eq "Bold") { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }
  $font = [System.Drawing.Font]::new("Segoe UI", $size, $style, [System.Drawing.GraphicsUnit]::Pixel)
  $brush = [System.Drawing.SolidBrush]::new((Color $color))
  $graphics.DrawString($value, $font, $brush, $x, $y)
  $font.Dispose()
  $brush.Dispose()
}

try {
  $graphics.Clear((Color "#10241b"))
  $glow = [System.Drawing.SolidBrush]::new((Color "#1e4630"))
  $graphics.FillEllipse($glow, 660, -250, 720, 720)
  $glow.Dispose()

  $lime = [System.Drawing.SolidBrush]::new((Color "#cbef9b"))
  $logo = RoundedRect 72 72 58 58 13
  $graphics.FillPath($lime, $logo)
  $logo.Dispose()
  DrawText "C+" 26 "#142820" 82 80 "Bold"
  DrawText "CardápioPró" 30 "#ffffff" 145 79 "Bold"
  DrawText "DELIVERY" 11 "#b5cdb9" 147 114 "Bold"

  DrawText "Cardápio digital" 64 "#ffffff" 70 204 "Bold"
  DrawText "e pedidos em" 64 "#ffffff" 70 282 "Bold"
  DrawText "um só painel." 64 "#cbef9b" 70 360 "Bold"
  DrawText "Do link do cliente à operação da sua loja." 25 "#c1d4c8" 74 475

  $paper = [System.Drawing.SolidBrush]::new((Color "#f8fbf4"))
  $card = RoundedRect 740 106 400 418 25
  $graphics.FillPath($paper, $card)
  $card.Dispose()
  DrawText "DO LINK À OPERAÇÃO" 14 "#688073" 772 137 "Bold"

  $rows = @(
    @{ Top = 190; Number = "01"; Heading = "Cardápio pelo link"; Detail = "Produtos e adicionais" },
    @{ Top = 290; Number = "02"; Heading = "Pedido no painel"; Detail = "Tudo no mesmo lugar" },
    @{ Top = 390; Number = "03"; Heading = "Equipe em movimento"; Detail = "Preparo e entrega" }
  )
  foreach ($row in $rows) {
    $white = [System.Drawing.SolidBrush]::new((Color "#ffffff"))
    $rowPath = RoundedRect 765 $row.Top 350 78 13
    $graphics.FillPath($white, $rowPath)
    $rowPath.Dispose()
    $white.Dispose()
    $numberBg = [System.Drawing.SolidBrush]::new((Color "#e7f5d9"))
    $numberPath = RoundedRect 780 ($row.Top + 17) 44 44 10
    $graphics.FillPath($numberBg, $numberPath)
    $numberPath.Dispose()
    $numberBg.Dispose()
    DrawText $row.Number 14 "#166a4b" 789 ($row.Top + 26) "Bold"
    DrawText $row.Heading 17 "#142820" 837 ($row.Top + 14) "Bold"
    DrawText $row.Detail 13 "#607168" 838 ($row.Top + 43)
  }

  $target = Join-Path $PSScriptRoot "../public/og-card.png"
  $bitmap.Save($target, [System.Drawing.Imaging.ImageFormat]::Png)
  Write-Output $target
}
finally {
  $lime.Dispose()
  $paper.Dispose()
  $graphics.Dispose()
  $bitmap.Dispose()
}
