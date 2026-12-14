# Troca a senha permanente deste computador por uma nova (exclusiva e aleatoria).
# A senha antiga deixa de funcionar imediatamente. Execute como administrador.
. (Join-Path $PSScriptRoot '_comum.ps1')
Garantir-Administrador $PSCommandPath
if (-not (Test-Path $Exe)) { Write-Host "MR SUPORTE (acesso permanente) nao esta instalado."; Read-Host "ENTER para sair"; exit 1 }
$senha = Nova-Senha
$saida = Executar-ComSaida ('--password "' + $senha + '"')
if ($saida -match 'Done!') {
    Write-Host ""
    Write-Host "Nova senha deste computador (anote agora, nao sera mostrada novamente):"
    Write-Host ""
    Write-Host "    $senha"
    Write-Host ""
} else {
    Write-Host "Nao foi possivel trocar a senha. Resposta: $saida"
}
Read-Host "ENTER para fechar"
