// MR SUPORTE — MR INFOR
//
// Modificação do RustDesk (AGPL-3.0). Este arquivo é novo e faz parte das
// alterações documentadas em MR-SUPORTE/MODIFICACOES.md.
//
// Papel: aplicar, no momento da compilação, um "perfil" (Técnico, Cliente ou
// Serviço) usando exatamente os mesmos mecanismos de configuração que o
// RustDesk já possui para clientes personalizados (HARD_SETTINGS,
// OVERWRITE_SETTINGS, BUILTIN_SETTINGS). Nenhum código de rede, criptografia
// ou autenticação é alterado.
//
// O perfil é escolhido pela variável de ambiente MR_PROFILE no momento do
// `cargo build`. Sem a variável, este módulo não faz nada e o programa se
// comporta como um RustDesk comum.

use serde_json::{json, Map, Value};
use std::collections::HashMap;
use std::sync::Once;

const PROFILE: Option<&str> = option_env!("MR_PROFILE");

static APPLY_ONCE: Once = Once::new();

/// Chamado no início de `load_custom_client`. Seguro para chamar várias vezes.
pub fn apply() {
    APPLY_ONCE.call_once(|| {
        if let Some(name) = PROFILE {
            if let Some(profile) = profile_json(name) {
                crate::common::apply_custom_client_data(to_map(profile));
            } else {
                // Perfil desconhecido: falha ruidosa em vez de rodar sem restrições.
                panic!("MR_PROFILE desconhecido: {name}");
            }
        }
    });
}

/// Nome do perfil compilado, se houver.
pub fn profile_name() -> Option<&'static str> {
    PROFILE
}

fn to_map(v: Value) -> HashMap<String, Value> {
    match v {
        Value::Object(m) => m.into_iter().collect(),
        _ => HashMap::new(),
    }
}

/// Configuração de cada perfil.
///
/// Chaves de primeiro nível (exceto app-name/default-settings/override-settings)
/// vão para HARD_SETTINGS: o usuário não consegue alterá-las.
/// `override-settings`: valores impostos (não editáveis na interface).
/// `default-settings`: valores iniciais (o usuário pode mudar).
pub fn profile_json(name: &str) -> Option<Value> {
    match name {
        // Equipe da MR INFOR: RustDesk completo, só marca e idioma.
        "tecnico" => Some(json!({
            "app-name": "MR-SUPORTE",
            "default-settings": {
                "lang": "pt-br"
            },
            "override-settings": {
                "hide-powered-by-me": "Y"
            }
        })),

        // Atendimento supervisionado: portátil, só recebe conexão, o cliente
        // precisa clicar em Aceitar, sem configurações nem instalação.
        "cliente" => Some(json!({
            "app-name": "MR-SUPORTE-CLIENTE",
            "conn-type": "incoming",
            "disable-settings": "Y",
            "disable-installation": "Y",
            "disable-ab": "Y",
            "disable-account": "Y",
            "override-settings": {
                "lang": "pt-br",
                "approve-mode": "click",
                "verification-method": "use-temporary-password",
                "enable-terminal": "N",
                "enable-tunnel": "N",
                "enable-camera": "N",
                "enable-record-session": "N",
                "enable-lan-discovery": "N",
                "enable-check-update": "N",
                "allow-auto-update": "N",
                "hide-server-settings": "Y",
                "hide-proxy-settings": "Y",
                "hide-network-settings": "Y",
                "hide-security-settings": "Y",
                "hide-stop-service": "Y",
                "hide-help-cards": "Y",
                "hide-powered-by-me": "Y",
                "disable-change-permanent-password": "Y",
                "disable-change-id": "Y",
                "disable-unlock-pin": "Y"
            }
        })),

        // Acesso não supervisionado: mesmo executável do Cliente, mas pode ser
        // instalado como serviço e só aceita a senha permanente (por computador).
        // A senha é definida pelo instalador, com `--password`, que exige
        // administrador. A janela de conexão NÃO é ocultada.
        "servico" => Some(json!({
            "app-name": "MR-SUPORTE-ACESSO",
            "conn-type": "incoming",
            "disable-settings": "Y",
            "disable-ab": "Y",
            "disable-account": "Y",
            "override-settings": {
                "lang": "pt-br",
                "approve-mode": "password",
                "verification-method": "use-permanent-password",
                "enable-terminal": "N",
                "enable-tunnel": "N",
                "enable-camera": "N",
                "enable-record-session": "N",
                "enable-lan-discovery": "N",
                "enable-check-update": "N",
                "allow-auto-update": "N",
                "hide-server-settings": "Y",
                "hide-proxy-settings": "Y",
                "hide-network-settings": "Y",
                "hide-security-settings": "Y",
                "hide-stop-service": "Y",
                "hide-help-cards": "Y",
                "hide-powered-by-me": "Y",
                "disable-change-id": "Y",
                "disable-unlock-pin": "Y",
                // O instalador precisa de `--password` mesmo com a interface
                // de configurações desativada (continua exigindo administrador).
                "allow-command-line-settings-when-settings-disabled": "Y"
            }
        })),

        _ => None,
    }
}

#[allow(dead_code)]
fn as_object(v: &Value) -> &Map<String, Value> {
    v.as_object().expect("profile must be a JSON object")
}

#[cfg(test)]
mod tests {
    use super::*;

    const NAMES: [&str; 3] = ["tecnico", "cliente", "servico"];

    fn get(name: &str) -> Map<String, Value> {
        as_object(&profile_json(name).unwrap()).clone()
    }

    fn ov(name: &str) -> Map<String, Value> {
        get(name)
            .get("override-settings")
            .and_then(|v| v.as_object())
            .cloned()
            .unwrap_or_default()
    }

    #[test]
    fn all_values_are_strings() {
        // read_custom_client_advanced_settings ignora valores que não sejam texto:
        // um booleano aqui seria descartado em silêncio.
        for n in NAMES {
            for (k, v) in get(n) {
                if k == "default-settings" || k == "override-settings" {
                    for (k2, v2) in v.as_object().unwrap() {
                        assert!(v2.is_string(), "{n}: {k}.{k2} não é string");
                    }
                } else {
                    assert!(v.is_string(), "{n}: {k} não é string");
                }
            }
        }
    }

    #[test]
    fn app_names_are_valid_for_the_installer() {
        // Mesma regra de platform::validate_install_app_name: letras, números,
        // hífen e underscore, sem espaço.
        let mut seen = std::collections::HashSet::new();
        for n in NAMES {
            let name = get(n)["app-name"].as_str().unwrap().to_owned();
            assert!(!name.is_empty());
            assert!(
                name.bytes()
                    .all(|b| b.is_ascii_alphanumeric() || b == b'-' || b == b'_'),
                "nome inválido: {name}"
            );
            assert!(seen.insert(name), "dois perfis com o mesmo app-name");
        }
    }

    #[test]
    fn unknown_profile_is_rejected() {
        assert!(profile_json("qualquer").is_none());
    }

    #[test]
    fn tecnico_keeps_full_functionality() {
        let p = get("tecnico");
        for k in ["conn-type", "disable-settings", "disable-installation"] {
            assert!(!p.contains_key(k), "técnico não deve ter {k}");
        }
    }

    #[test]
    fn cliente_is_locked_down_and_needs_click() {
        let p = get("cliente");
        assert_eq!(p["conn-type"], "incoming");
        assert_eq!(p["disable-settings"], "Y");
        assert_eq!(p["disable-installation"], "Y");
        let o = ov("cliente");
        assert_eq!(o["approve-mode"], "click");
        assert_eq!(o["disable-change-permanent-password"], "Y");
    }

    #[test]
    fn servico_uses_only_permanent_password_and_can_install() {
        let p = get("servico");
        assert_eq!(p["conn-type"], "incoming");
        // --silent-install é bloqueado se disable-installation estiver ativo.
        assert!(!p.contains_key("disable-installation"));
        let o = ov("servico");
        assert_eq!(o["approve-mode"], "password");
        assert_eq!(o["verification-method"], "use-permanent-password");
        // --password é bloqueado se isto estiver ativo.
        assert!(!o.contains_key("disable-change-permanent-password"));
        assert_eq!(o["allow-command-line-settings-when-settings-disabled"], "Y");
        // Nunca ocultar a janela de conexão: nada de acesso invisível.
        assert!(!o.contains_key("allow-hide-cm"));
    }

    #[test]
    fn restricted_profiles_do_not_open_server_settings() {
        for n in ["cliente", "servico"] {
            let o = ov(n);
            for k in [
                "hide-server-settings",
                "hide-proxy-settings",
                "hide-network-settings",
            ] {
                assert_eq!(o[k], "Y", "{n}: {k}");
            }
            // Nenhum servidor próprio embutido: usa os públicos do RustDesk.
            for k in [
                "custom-rendezvous-server",
                "relay-server",
                "api-server",
                "key",
            ] {
                assert!(!o.contains_key(k), "{n}: não deve definir {k}");
            }
        }
    }
}
