# MR SUPORTE: registro de modificações (AGPL-3.0)

O MR SUPORTE é uma versão modificada do **RustDesk** (https://github.com/rustdesk/rustdesk), Copyright © Purslane Tech Pte. Ltd., licenciado sob a **GNU AGPL-3.0**. Versão-base: commit `536249f` (1.5.5). O texto da licença está no arquivo `LICENCE` na raiz do repositório e **não foi alterado**.

As modificações são de responsabilidade da MR INFOR. O RustDesk original não endossa este software.

## Obrigações que você assume ao distribuir
- Manter o fork **público**, com o código-fonte completo e as alterações abaixo.
- Quem receber o executável (técnicos, clientes) deve poder obter o código-fonte correspondente. Indique o endereço do fork no manual ou no site (a janela "sobre" ainda aponta para o projeto original).
- Não remover os avisos de copyright e licença existentes nos arquivos.
- Se hospedar o MR SUPORTE como serviço de rede, a AGPL exige oferecer o código aos usuários desse serviço.

## Marca
"RustDesk" e seu logotipo são marcas de seus titulares. O MR SUPORTE usa o nome e o logo da MR INFOR. Algumas mensagens internas ainda podem citar "RustDesk"; revise antes de uma distribuição ampla.

## Arquivos novos
| Arquivo | Função |
|---|---|
| `src/mr_suporte_profile.rs` | Perfis Técnico/Cliente/Serviço escolhidos na compilação (`MR_PROFILE`), com testes |
| `flutter/lib/mr_suporte/mr_cliente_panel.dart` | Tela simplificada do Cliente/Serviço |
| `flutter/assets/mr_logo.png`, `res/mr_icon.*` | Logo e ícone MR INFOR |
| `.github/workflows/mr-suporte.yml` | Compilação dos três executáveis |
| `MR-SUPORTE/installer/*` | Instalador do acesso permanente e scripts de senha |
| `MR-SUPORTE/*.md` | Esta documentação |

## Arquivos do RustDesk alterados
| Arquivo | Alteração |
|---|---|
| `src/common.rs` | `read_custom_client` dividido em verificação de assinatura + `apply_custom_client_data` (a verificação continua intacta); `load_custom_client` chama o perfil embutido |
| `src/lib.rs` | Registra o módulo `mr_suporte_profile` |
| `flutter/lib/desktop/pages/desktop_home_page.dart` | Usa a tela simplificada nos perfis Cliente/Serviço |
| `flutter/lib/common.dart` | Título da janela sem hífen; cor de destaque azul MR INFOR |
| `flutter/windows/runner/Runner.rc` | Nome, empresa e descrição do executável (mantém o aviso de copyright original) |
| `flutter/windows/runner/resources/app_icon.ico`, `res/icon.ico` | Ícone MR INFOR |
| `.gitignore` | Libera os novos PNGs |

Nenhum código de rede, criptografia, autenticação ou transferência de arquivos foi modificado.
