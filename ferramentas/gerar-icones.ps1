# Bíblia Traduzida 1.0: gera os ícones deste app a partir do ícone do site
# (ui\imagens\icone.png, copiado de biblia-traduzida-site\assets\imagens\icone.png, 256 px).
#   Linux: linux\biblia-traduzida.png (256 px)
# Uso: powershell -ExecutionPolicy Bypass -File ferramentas\gerar-icones.ps1
Add-Type -AssemblyName System.Drawing
$app = Split-Path -Parent $PSScriptRoot  # raiz deste repositório
$origem = Join-Path $app 'ui\imagens\icone.png'
$grande = [Drawing.Image]::FromFile($origem)
$marrom = [Drawing.Color]::FromArgb(255, 0x5B, 0x34, 0x18)

function Novo([int]$n) {
  $bmp = New-Object Drawing.Bitmap $n, $n, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::HighQuality
  $g.PixelOffsetMode = [Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.Clear([Drawing.Color]::Transparent)
  return @($bmp, $g)
}
function Bytes($bmp) { $ms = New-Object IO.MemoryStream; $bmp.Save($ms, [Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose(); return ,$ms.ToArray() }
# Ícone inteiro, do tamanho n
function Inteiro([int]$n) { $b, $g = Novo $n; $g.DrawImage($grande, 0, 0, $n, $n); $g.Dispose(); return ,(Bytes $b) }
# Redondo: círculo marrom com o ícone um pouco menor dentro
function Redondo([int]$n) {
  $b, $g = Novo $n
  $br = New-Object Drawing.SolidBrush $marrom
  $g.FillEllipse($br, 0, 0, $n - 1, $n - 1); $br.Dispose()
  $m = [int]($n * 0.08); $g.DrawImage($grande, $m, $m, $n - 2 * $m, $n - 2 * $m); $g.Dispose()
  return ,(Bytes $b)
}
# Frente do ícone adaptativo: tela de 108 dp com o ícone em 76 dp no meio (fundo marrom em themes.xml)
function Frente([int]$n) {
  $b, $g = Novo $n
  $t = [int]($n * 76 / 108); $m = [int](($n - $t) / 2)
  $g.DrawImage($grande, $m, $m, $t, $t); $g.Dispose()
  return ,(Bytes $b)
}

# Linux: 256 px para a janela e o menu (.desktop)
$destPng = Join-Path $app 'linux\biblia-traduzida.png'
New-Item -ItemType Directory -Force (Split-Path $destPng) | Out-Null
Copy-Item $origem $destPng -Force
"$destPng"
$grande.Dispose()
