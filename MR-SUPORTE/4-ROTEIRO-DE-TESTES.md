# Roteiro de testes (execute antes de entregar aos clientes)

**Nenhum destes testes foi executado ainda.** Os executáveis nunca foram rodados em Windows por quem os desenvolveu. Marque cada item só depois de executá-lo e anote o que viu. Use duas máquinas Windows 10/11 com internet: **A** (técnico) e **B** (cliente). Para o item 12, use uma máquina de teste ou uma VM, nunca um computador de produção.

| # | Teste | Como executar | Resultado esperado | Status |
|---|---|---|---|---|
| 1 | Inicialização | Abrir `MR SUPORTE Tecnico.exe` em A e `MR SUPORTE Cliente.exe` em B | As duas janelas abrem em português, com logo e azul MR INFOR | ⬜ não executado |
| 2 | Obtenção do ID | Observar B | ID numérico aparece e o indicador fica verde "Pronto para atendimento" | ⬜ |
| 3 | Senha temporária | Observar o Cliente | **Por decisão de projeto o Cliente não exibe senha** (autorização por clique). A senha temporária existe só no Técnico (Configurações > Segurança) | ⬜ |
| 4 | Cópia do ID | Clicar em **Copiar ID** em B e colar no Bloco de Notas | O ID colado é igual ao exibido | ⬜ |
| 5 | Conexão | Em A, digitar o ID de B e conectar | B recebe pedido de autorização | ⬜ |
| 6 | Autorização | Em B, clicar **Aceitar** (e antes, testar **Recusar**) | Aceitar: A vê a tela de B. Recusar: A recebe a recusa. Sem clique, A não entra | ⬜ |
| 7 | Mouse e teclado | Em A, mover o mouse e digitar no Bloco de Notas de B | B reage | ⬜ |
| 8 | Transferência de arquivos | Em A, abrir a transferência e enviar um arquivo para B | Arquivo chega íntegro | ⬜ |
| 9 | Encerramento | Fechar a conexão por A; repetir por B | Sessão termina nos dois lados | ⬜ |
| 10 | Cliente portátil | Em B, rodar o Cliente sem instalar; conferir "Programas e Recursos" e serviços | Nenhum programa nem serviço novo; pastas criadas só em `%LOCALAPPDATA%\mr-suporte-cliente` e `%APPDATA%\MR-SUPORTE-CLIENTE` | ⬜ |
| 11 | Travas do Cliente | No Cliente, procurar configurações, menu, servidor | Nenhuma opção de configuração/servidor acessível | ⬜ |
| 12 | Instalação do serviço | Em B (teste), rodar o instalador como administrador | Assistente pede confirmação, mostra ID e senha no final; `services.msc` lista "MR-SUPORTE-ACESSO Service" automático e em execução | ⬜ |
| 13 | Acesso após reinício | Reiniciar B, **sem logar**, e conectar de A com ID + senha | A conecta sem ninguém usar B (pode aparecer a tela de login do Windows) | ⬜ |
| 14 | Trocar senha | Rodar `Trocar-Senha.ps1` em B | Senha antiga recusada, nova aceita | ⬜ |
| 15 | Revogar | Rodar `Revogar-Acesso.ps1` em B | Nenhuma senha conecta mais | ⬜ |
| 16 | Desinstalar | Remover "MR-SUPORTE-ACESSO" em Aplicativos | Serviço e pasta removidos | ⬜ |
| 17 | Coexistência | Abrir Técnico e Cliente **no mesmo PC** ao mesmo tempo | Ambos funcionam, com IDs diferentes | ⬜ |
| 18 | Instalador silencioso | Rodar o instalador com `/VERYSILENT` | Recusa e explica por quê | ⬜ |

## Pontos que merecem atenção especial
- **Itens 12 e 13** dependem de partes que nunca rodaram: o instalador (Inno Setup), a leitura da saída do `--password` e o `--get-id`. É onde a probabilidade de ajustes é maior. Se a tela final mostrar "FALHA", envie o motivo.
- No item 5, confirme que o RustDesk **não** deixa entrar só com a senha temporária no Cliente. Se deixar, o modo de autorização não está como projetado: avise.
- O Windows SmartScreen vai alertar sobre os `.exe` (sem assinatura digital). Anote se algum antivírus bloqueou ou colocou em quarentena.
