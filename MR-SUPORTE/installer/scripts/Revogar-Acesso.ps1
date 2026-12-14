# Revoga o acesso remoto permanente SEM desinstalar: apaga a senha permanente.
# Sem senha, ninguem consegue se conectar. Para remover tudo, desinstale
# "MR-SUPORTE-ACESSO" em Configuracoes > Aplicativos. Execute como administrador.
. (Join-Path $PSScriptRoot '_comum.ps1')
Garantir-Administrador $PSCommandPath
if (-not (Test-Path $Exe)) { Write-Host "MR SUPORTE (acesso permanente) nao esta instalado."; Read-Host "ENTER para sair"; exit 1 }
$r = Read-Host "Revogar o acesso remoto permanente deste computador? (digite S para confirmar)"
if ($r -ne 'S' -and $r -ne 's') { Write-Host "Cancelado."; exit 0 }
$saida = Executar-ComSaida '--password ""'
if ($saida -match 'Done!') { Write-Host "Acesso revogado: a senha permanente foi apagada." }
else { Write-Host "Nao foi possivel revogar. Resposta: $saida" }
Read-Host "ENTER para fechar"
