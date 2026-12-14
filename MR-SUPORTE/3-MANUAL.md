# MR SUPORTE: manual de uso

## Para a equipe técnica (MR SUPORTE Técnico)

`MR SUPORTE Tecnico.exe` abre direto, sem instalar. Para uso diário, instale pelo botão de instalação dentro do programa.

**Atendimento supervisionado**
1. Peça ao cliente que abra o MR SUPORTE Cliente e leia o **ID** que aparece.
2. No Técnico, digite o ID no campo "Controlar computador remoto" e clique em **Conectar**.
3. O cliente verá uma janela pedindo autorização. Peça que ele clique em **Aceitar**.
4. Ao terminar, feche a janela da conexão.

O histórico de conexões fica na lista de sessões recentes. Transferência de arquivos, reinício remoto e chat estão disponíveis na barra da conexão.

**Senha permanente no seu próprio computador (opcional):** Configurações > Segurança.

## Para o cliente (MR SUPORTE Cliente)

1. Dê dois cliques em `MR SUPORTE Cliente.exe`. Não precisa instalar.
2. Aguarde o indicador ficar verde ("Pronto para atendimento").
3. Informe o **ID** à equipe da MR INFOR (botão **Copiar ID**).
4. Quando o técnico se conectar, clique em **Aceitar**.

O cliente só recebe conexões e não consegue alterar configurações.

**O que fica no computador:** na primeira execução o programa se extrai para `%LOCALAPPDATA%\mr-suporte-cliente` (e guarda o ID em `%APPDATA%\MR-SUPORTE-CLIENTE`). Não instala serviço nem inicia com o Windows. Para remover por completo, feche o programa e apague essas duas pastas.

**Aviso do Windows:** como o programa não tem assinatura digital paga, o Windows SmartScreen e alguns antivírus podem alertar. Clique em "Mais informações" > "Executar assim mesmo". Isso é comum em ferramentas de acesso remoto. Não desative o antivírus.

## Acesso não supervisionado (instalador)

Use **somente** em computadores que o proprietário autorizou.

1. No computador do cliente, execute `MR SUPORTE Acesso Permanente.exe` como administrador.
2. Marque a confirmação de autorização e siga o assistente.
3. Na última tela aparecem o **ID** e a **senha permanente**, exclusivos daquele computador. **Anote no gerenciador de senhas da MR INFOR**: ela não é gravada em nenhum arquivo e não será mostrada de novo.
4. Para conectar, use o Técnico, digite o ID e a senha. Não é preciso ninguém na máquina. A janela de conexão continua visível no computador do cliente.

**Trocar a senha:** em `C:\Program Files\MR-SUPORTE-ACESSO\`, clique com o botão direito em `Trocar-Senha.ps1` > Executar com o PowerShell (confirme o aviso de administrador). A senha antiga deixa de valer imediatamente.

**Revogar o acesso:** `Revogar-Acesso.ps1` na mesma pasta apaga a senha, e ninguém consegue conectar. Para remover o serviço de vez, desinstale **MR-SUPORTE-ACESSO** em Configurações > Aplicativos.

## O que o MR SUPORTE não faz

- **Não há controle central.** Usamos os servidores públicos do RustDesk, sem painel nem lista de computadores autorizados. A autorização é "quem tem a senha ou o ID e o clique do cliente". A revogação é feita no próprio computador (trocar a senha, revogar ou desinstalar).
- **Não há atualização automática.** Novas versões de segurança do RustDesk precisam ser incorporadas e recompiladas.
- **Os servidores públicos não têm garantia de disponibilidade.** Podem ficar lentos ou indisponíveis. Para uso comercial contínuo, avalie um servidor próprio no futuro.
- Sem permissão de administrador, o Cliente portátil não controla janelas elevadas (UAC) nem a tela de login. O acesso permanente (serviço) não tem essa limitação.
