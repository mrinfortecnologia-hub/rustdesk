# Funcoes comuns dos scripts de manutencao do MR SUPORTE (acesso permanente).
$ErrorActionPreference = 'Stop'
$NomeApp = 'MR-SUPORTE-ACESSO'
$Exe = Join-Path $env:ProgramFiles "$NomeApp\$NomeApp.exe"

function Garantir-Administrador([string]$CaminhoScript) {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    $adm = (New-Object Security.Principal.WindowsPrincipal $id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $adm) {
        Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$CaminhoScript`""
        exit
    }
}

# O RustDesk e um app grafico: o "| more" faz o cmd esperar e devolver a saida.
function Executar-ComSaida([string]$Argumentos) {
    $tmp = Join-Path $env:TEMP ("mrs_" + [guid]::NewGuid().ToString('N') + '.txt')
    $linha = '/s /c ""' + $Exe + '" ' + $Argumentos + ' 2>&1 | more > "' + $tmp + '""'
    Start-Process cmd.exe -ArgumentList $linha -Wait -WindowStyle Hidden
    $saida = ''
    if (Test-Path $tmp) { $saida = (Get-Content $tmp -Raw); Remove-Item $tmp -Force }
    return $saida
}

function Nova-Senha {
    $a = 'ABCDEFGHJKMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789'
    $n = $a.Length; $m = 256 - (256 % $n)
    $b = New-Object byte[] 1
    $r = [Security.Cryptography.RandomNumberGenerator]::Create()
    $s = ''
    while ($s.Length -lt 20) { $r.GetBytes($b); if ($b[0] -lt $m) { $s += $a[$b[0] % $n] } }
    return $s
}
