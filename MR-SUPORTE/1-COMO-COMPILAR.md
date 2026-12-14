# Como gerar os executáveis do MR SUPORTE

Tudo é compilado de graça pelo GitHub Actions, em máquinas Windows do GitHub. Você não precisa instalar Rust, Flutter nem Visual Studio. Leva de 1 a 2 horas, na primeira vez.

**Requisito da licença (AGPL-3.0):** o repositório do fork precisa ser **público**. Isso também é o que cobre a obrigação de disponibilizar o código-fonte aos clientes que receberem os executáveis.

## Passo a passo

1. Crie uma conta gratuita em github.com (se ainda não tiver).
2. Abra https://github.com/rustdesk/rustdesk e clique em **Fork**. Mantenha o fork **público**.
3. No seu computador, com o Git instalado, abra um terminal e rode (troque `SEU-USUARIO`):

   ```
   git clone --recurse-submodules https://github.com/SEU-USUARIO/rustdesk.git
   cd rustdesk
   git reset --hard 536249f
   ```
   O `536249f` é a versão exata do RustDesk em que as alterações foram feitas. Usar outra versão pode quebrar a compilação.
4. Copie o conteúdo da pasta `arquivos-alterados` (do pacote que você recebeu) para dentro da pasta `rustdesk`, aceitando substituir os arquivos existentes. Mantenha a estrutura de pastas.
   - Alternativa: `git apply mr-suporte.patch` (aplica as mesmas alterações).
5. Envie para o GitHub:
   ```
   git add -A
   git commit -m "MR SUPORTE"
   git push --force origin master
   ```
6. No GitHub, abra o seu fork > aba **Actions**. Se aparecer um aviso, clique em **I understand my workflows, go ahead and enable them**.
7. Escolha **MR SUPORTE - Compilar** na lista da esquerda > **Run workflow** > **Run workflow**.
8. Aguarde. Quando terminar (ícone verde), abra a execução e baixe, em **Artifacts**:
   - `mr-suporte-tecnico` → `MR SUPORTE Tecnico.exe`
   - `mr-suporte-cliente` → `MR SUPORTE Cliente.exe`
   - `mr-suporte-servico` → `MR SUPORTE Acesso Permanente.exe` (instalador)

   Cada um vem com um `SHA256.txt` para conferir a integridade.

## Se falhar

Abra a execução, clique no passo que ficou vermelho e envie o texto do erro. Falhas na primeira compilação são esperadas e normalmente se resolvem com um ajuste pequeno.

Um caso conhecido: se o passo "Replace engine" acusar `SHA-256 mismatch`, o RustDesk publicou um motor Flutter novo. Copie o hash atual do arquivo `.github/workflows/flutter-build.yml` do repositório oficial.
