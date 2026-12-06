# Bíblia Traduzida - Linux 1.1: testes por script, no Windows (rode depois de linux\empacotar.sh e linux\testar-wslg.sh,
# que já tira os prints do app de verdade no WSLg).
#  1. Texto do Copiar (João 3:16 marcado e Lucas 17 inteiro) no Edge, conferido com o formato do site,
#     e o "lembrar o último capítulo".
#  2. Palavras proibidas nos textos do app, no LEIA-ME do pacote, no README e no RELEASE.md = 0.
#  3. (1.1) Ícone e título do topo abrem o Início; Gênesis 1:3 com a vírgula depois da aspa; GitHub do app no Sobre.
# Saída: release-1.1\_capturas\resultado-testes.txt (fora do git)
# Uso (na pasta deste repositório): powershell -ExecutionPolicy Bypass -File ferramentas\testes.ps1
$ErrorActionPreference = 'Continue'
$raiz  = Split-Path -Parent $PSScriptRoot
$out   = Join-Path $raiz 'release-1.1\_capturas'
New-Item -ItemType Directory -Force $out | Out-Null
$edge  = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
$perfil = Join-Path $env:TEMP 'traduzida-linux-edge-perfil'
$base  = 'file:///' + ((Join-Path $raiz 'ui\index.html') -replace '\\', '/')
$log = New-Object Collections.Generic.List[string]
function L($s) { $log.Add($s); $s }

# ---------- 1. Texto do Copiar e lembrar ----------
function TextoCopiar($q) {
  $dom = Join-Path $env:TEMP 'traduzida-linux-dom.txt'
  Start-Process -FilePath $edge -Wait -NoNewWindow -RedirectStandardOutput $dom -ArgumentList `
    '--headless', '--disable-gpu', '--allow-file-access-from-files', "--user-data-dir=`"$perfil-dom`"", '--virtual-time-budget=4000', '--dump-dom', "`"$base$q`""
  $h = [IO.File]::ReadAllText($dom, [Text.Encoding]::UTF8)
  if ($h -match '(?s)<pre id="teste-copiar" hidden="">(.*?)</pre>') {
    return [uri]::UnescapeDataString($Matches[1])
  }
  return $null
}
$assin = "`n`n—`nBíblia Traduzida`nTraduzida do inglês (WEB, domínio público) com ajuda de IA`nProjeto aberto: https://github.com/RomuloCSR/biblia-traduzida-aplicativo-linux`nDoação espontânea para a obra via PIX: 21980934118"
$jo = TextoCopiar '?copiar=1&cap=43-3&marcar=16'
$ok1 = $jo -and $jo.StartsWith("João 3:16`n`n[16] ") -and $jo.EndsWith("https://www.biblialivre.app.br/biblia-traduzida/joao/joao3.html$assin")
L "1a. Copiar João 3:16 marcado: $(if ($ok1) {'OK'} else {'FALHOU'})"
if ($jo) { [IO.File]::WriteAllText((Join-Path $out 'copiar-joao-3-16.txt'), $jo, (New-Object Text.UTF8Encoding $false)) }
$lc = TextoCopiar '?copiar=1&cap=42-17'
$ok2 = $lc -and $lc.Contains("[36] (sem texto neste versículo na fonte)") -and $lc.StartsWith("Lucas 17`n`n[1] ") -and $lc.EndsWith("lucas/lucas17.html$assin")
L "1b. Copiar Lucas 17 inteiro (com o 36 vazio): $(if ($ok2) {'OK'} else {'FALHOU'})"

$dom2 = Join-Path $env:TEMP 'traduzida-linux-dom2.txt'
$lembrar = 'file:///' + ((Join-Path $PSScriptRoot 'teste-lembrar.html') -replace '\\', '/')
Start-Process -FilePath $edge -Wait -NoNewWindow -RedirectStandardOutput $dom2 -ArgumentList `
  '--headless', '--disable-gpu', '--allow-file-access-from-files', "--user-data-dir=`"$perfil-lembrar`"", '--virtual-time-budget=6000', '--dump-dom', "`"$lembrar`""
$h2 = [IO.File]::ReadAllText($dom2)
L "1c. Lembrar o último capítulo (Gênesis 4, fecha e abre): $(if ($h2 -match 'LEMBROU_OK') {'OK'} else {'FALHOU'})"

# ---------- 2. Palavras proibidas ----------
$tmp = Join-Path $env:TEMP 'traduzida-linux-pacote'
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $tmp | Out-Null
tar -xzf (Join-Path $raiz 'release-1.1\BibliaTraduzida-Linux.tar.gz') -C $tmp
$proibidas = 'popular', 'pouca prática', 'criança', '(?<![-\w])child(ren)?\b', 'World English', 'youtube', 'adsense', 'publicidade', '[A-Za-z0-9._-]+@[A-Za-z0-9-]+\.[a-z]{2,}'
$arquivos = @(Get-ChildItem (Join-Path $raiz 'ui') -Recurse -File | Where-Object { $_.Name -ne 'biblia.js' -and $_.Extension -ne '.png' })
$arquivos += Get-ChildItem (Join-Path $raiz 'linux') -File -Filter *.sh
$arquivos += Get-ChildItem (Join-Path $raiz 'linux\src\app_linux.c')
$arquivos += Get-ChildItem (Join-Path $tmp 'BibliaTraduzida\LEIA-ME.txt')
$arquivos += Get-ChildItem (Join-Path $raiz 'README.md') -ErrorAction SilentlyContinue
$arquivos += Get-ChildItem (Join-Path $raiz 'release-1.1\RELEASE.md') -ErrorAction SilentlyContinue
$achou = 0
foreach ($f in $arquivos) {
  $txt = [IO.File]::ReadAllText($f.FullName, [Text.Encoding]::UTF8)
  foreach ($p in $proibidas) {
    $m = [regex]::Matches($txt, $p, 'IgnoreCase')
    if ($m.Count) { $achou += $m.Count; L "   PROIBIDA '$p' x$($m.Count) em $($f.FullName)" }
  }
}
L "2. Palavras proibidas nos textos do app, LEIA-ME do pacote, README e RELEASE.md ($($arquivos.Count) arquivos): $achou"
$n = (Get-ChildItem $out -Filter 'linux-*.png').Count
L "   (prints do app no WSLg em release-1.1\_capturas: $n)"
# ---------- 3. Início pelo ícone e pelo título (1.1) ----------
$dom3 = Join-Path $env:TEMP 'traduzida-linux-dom3.txt'
$inicio = 'file:///' + ((Join-Path $PSScriptRoot 'teste-inicio.html') -replace '\\', '/')
Start-Process -FilePath $edge -Wait -NoNewWindow -RedirectStandardOutput $dom3 -ArgumentList `
  '--headless', '--disable-gpu', '--allow-file-access-from-files', "--user-data-dir=`"$perfil-inicio`"", '--virtual-time-budget=6000', '--dump-dom', "`"$inicio`""
$h3 = [IO.File]::ReadAllText($dom3)
$r5 = if ($h3 -match '<pre id="r">(.*?)</pre>') { $Matches[1] } else { 'sem resposta' }
$okGh = $r5 -match ('GITHUB=' + [regex]::Escape([uri]::EscapeDataString('https://github.com/RomuloCSR/biblia-traduzida-aplicativo-linux')) + '(\s|$)')
foreach ($k in 'ROTULO', 'ICONE', 'TITULO', 'ABRIU', 'GN13') { L "3. $k`: $(if ($r5 -match "$k`_OK") {'OK'} else {'FALHOU'})" }
L "3. GitHub do app no Sobre: $(if ($okGh) {'OK'} else {'FALHOU'})"

[IO.File]::WriteAllText((Join-Path $out 'resultado-testes.txt'), ($log -join "`r`n"), (New-Object Text.UTF8Encoding $false))
