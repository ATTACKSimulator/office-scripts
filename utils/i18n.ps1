# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

# Language selection and translations
$script:CurrentLanguage = "en"

$script:Translations = @{
    "en" = @{
        # Prompt
        "continue_prompt" = "[?] Do you want to continue? (Y/n)"
        "script_stopped" = "Script execution stopped."

        # Connect
        "module_not_installed" = "The module ExchangeOnlineManagement is not installed."
        "install_module_prompt" = "Do you want to install it now? (Y/n)"
        "module_required" = "The ExchangeOnlineManagement module is required. Please install it manually."

        # Download
        "data_downloaded" = "Data downloaded successfully."
        "download_failed" = "Failed to download data from {0}. Error: {1}"
        "download_empty" = "The downloaded list is empty."
        "downloading_domains" = "Downloading the list of domains from ATTACK Simulator..."
        "downloading_ips" = "Downloading the list of IP addresses from ATTACK Simulator..."
        "downloading_landing_domains" = "Downloading the list of landing page domains from ATTACK Simulator..."

        # Data/Custom
        "custom_email_domains_prompt" = "[?] Would you like to add custom email domains? (y/N)"
        "custom_landing_domains_prompt" = "[?] Would you like to add custom landing page domains? (y/N)"
        "enter_custom_email_domains" = "Please type your custom email domains."
        "enter_custom_landing_domains" = "Please type your custom landing page domains."
        "enter_domains_comma_separated" = "Please enter the custom domains separated by commas."
        "custom_domains_added" = "Custom domains added successfully."
        "invalid_domain_custom" = "Invalid domain: {0}"
        "please_try_again" = "Please try again."

        # Safe URLs
        "removing_url" = "Removing {0} from the safe urls list."

        # Defender
        "updated_connection_filter" = "Updated the default Connection Filter Policy with the new allowed IPs."
        "no_connection_filter" = "No default Connection Filter Policy found."
        "removed_ips_connection_filter" = "Removed the ATTACK Simulator IPs from the default Connection Filter Policy."
        "missing_ips" = "The following IP addresses are missing from the Connection Filter Policy:"
        "all_ips_added" = "All IP addresses are added to the Connection Filter Policy."
        "existing_simulation_found" = "Existing simulation found. Updating..."
        "no_changes_detected" = "No changes detected. Skipping..."
        "added_ips_domains" = "Added {0} new IPs and {1} new domains to the Third Party Phishing Simulation configuration."
        "removed_ips_domains" = "Removed {0} IPs and {1} domains from the Third Party Phishing Simulation configuration."
        "updated_phishing_simulation" = "Successfully updated the Third Party Phishing Simulation configuration."
        "no_simulation_found" = "No existing simulation found. Creating new configuration..."
        "added_phishing_simulation" = "Successfully added new Third Party Phishing Simulation configuration."
        "created_phishing_simulation_policy" = "Created the Third Party Phishing Simulation policy (PhishSimOverridePolicy)."
        "removed_phishing_simulation" = "Successfully removed the Third Party Phishing Simulation configuration."
        "no_existing_simulation" = "No existing simulation found."
        "checking_updates" = "Existing simulation found. Checking for updates..."
        "missing_domains_simulation" = "We've found missing domains in the simulation configuration:"
        "all_domains_up_to_date" = "All email domains are up to date."
        "missing_ips_simulation" = "We've found missing IPs in the simulation configuration:"
        "all_ips_up_to_date" = "All IPs are up to date."
        "adding_defender_settings" = "Adding ATTACK Simulator settings to Microsoft 365 Defender..."
        "removing_defender_settings" = "Removing ATTACK Simulator settings from Microsoft 365 Defender..."
        "checking_defender_settings" = "Checking ATTACK Simulator settings in Microsoft 365 Defender..."

        # Defender for Endpoint (TiIndicators)
        "graph_module_not_installed" = "The Microsoft.Graph.Security module is not installed."
        "install_graph_module_prompt" = "Do you want to install it now? (Y/n)"
        "graph_module_required" = "The Microsoft.Graph.Security module is required. Please install it manually."
        "connecting_defender_endpoint" = "Connecting to Microsoft Defender for Endpoint..."
        "connected_defender_endpoint" = "Connected to Microsoft Defender for Endpoint."
        "adding_defender_endpoint_indicators" = "Adding ATTACK Simulator indicators to Microsoft Defender for Endpoint..."
        "removing_defender_endpoint_indicators" = "Removing ATTACK Simulator indicators from Microsoft Defender for Endpoint..."
        "checking_defender_endpoint_indicators" = "Checking ATTACK Simulator indicators in Microsoft Defender for Endpoint..."
        "indicator_added_domain" = "Added allow indicator for domain: {0}"
        "indicator_added_ip" = "Added allow indicator for IP: {0}"
        "indicator_exists_domain" = "Allow indicator already exists for domain: {0}"
        "indicator_exists_ip" = "Allow indicator already exists for IP: {0}"
        "indicator_removed_domain" = "Removed allow indicator for domain: {0}"
        "indicator_removed_ip" = "Removed allow indicator for IP: {0}"
        "missing_indicators_domains" = "The following domain indicators are missing from Defender for Endpoint:"
        "missing_indicators_ips" = "The following IP indicators are missing from Defender for Endpoint:"
        "all_domain_indicators_present" = "All domain indicators are present in Defender for Endpoint."
        "all_ip_indicators_present" = "All IP indicators are present in Defender for Endpoint."
        "failed_add_indicator" = "Failed to add indicator for {0}: {1}"
        "failed_remove_indicator" = "Failed to remove indicator for {0}: {1}"
        "no_indicators_found" = "No ATTACK Simulator indicators found in Defender for Endpoint."
        "defender_endpoint_add_intro" = "This script will add ATTACK Simulator domains and IPs as allow indicators in Microsoft Defender for Endpoint. This prevents SmartScreen blocks for simulation URLs. A login prompt will appear shortly."
        "defender_endpoint_remove_intro" = "This script will remove ATTACK Simulator allow indicators from Microsoft Defender for Endpoint. A login prompt will appear shortly."
        "defender_endpoint_check_intro" = "This script will check ATTACK Simulator allow indicators in Microsoft Defender for Endpoint. A login prompt will appear shortly."
        "defender_endpoint_label" = " - Defender for Endpoint: Add allow indicators for {0} domains and {1} IPs to prevent SmartScreen blocks"

        # Allowed Senders
        "invalid_domain" = "Invalid domain format: {0}"
        "updated_antispam_policy" = "Updated the default Antispam Inbound Policy with the new allowed domains."
        "no_antispam_policy" = "No default Antispam Inbound Policy found."
        "removing_domains" = "Removing domains: {0}"
        "unexpected_data_type" = "Unexpected data type in AllowedSenderDomains"
        "missing_domains_antispam" = "The following email domains are missing from the Antispam Inbound Policy:"
        "all_domains_added" = "All required domains are added to the Antispam Inbound Policy."

        # Transport Rule
        "creating_transport_rule" = "Creating the transport rule '{0}'..."
        "transport_rule_created" = "The transport rule '{0}' has been created."
        "transport_rule_exists" = "The transport rule '{0}' already exists with our current sending IPs."
        "failed_create_transport_rule" = "Failed to create transport rule '{0}': {1}"
        "transport_rule_not_exist" = "The transport rule '{0}' does not exist."
        "transport_rule_exists_check" = "The transport rule '{0}' exists."
        "removing_transport_rule" = "Removing the transport rule '{0}'..."
        "transport_rule_removed" = "The transport rule '{0}' has been removed."
        "failed_remove_transport_rule" = "Failed to remove transport rule '{0}': {1}"

        # Safe Senders
        "domains_added_safe_senders" = "The following domains have been added to the safe senders list for {0}: {1}"
        "failed_update_safe_senders" = "Failed to update safe senders for {0}: {1}"
        "failed_retrieve_mailboxes" = "Failed to retrieve mailboxes: {0}"
        "enter_email_check" = "Type an email address to check if it has the correct safe senders configuration."
        "email_prompt" = "Email address (or press enter to use a random one from your account)"
        "using_email" = "Using email address: {0}"
        "invalid_email" = "Invalid email address: {0}"
        "safe_sender_config_for" = "The safe sender configuration for {0} is:"
        "safe_sender_config_complete" = "The safe sender configuration for {0}."
        "domains_removed_safe_senders" = "The following domains have been removed from the safe senders list for {0}: {1}"

        # Review
        "script_will_add" = "The script will add the following settings:"
        "allowed_senders_label" = " - Allowed Senders ({0}): {1}"
        "transport_rule_label" = " - Transport Rule: skip spam filtering for mail from our sending IPs ({0}): {1}"
        "safe_senders_label" = " - Safe Senders ({0}): {1}"
        "defender_ips_label" = " - Defender: Add the following IPs to the IP Allow List ({0}): {1}"
        "defender_email_domains_label" = " - Defender: Advanced Delivery domains, our sender domains and ats.<domain> ({0}): {1}"
        "review_confirm" = "Please review the settings and confirm"

        # Whitelist
        "whitelist_intro" = "This script will whitelist ATTACK Simulator in Office 365. It combines the transport rule, safe senders, allowed senders and Microsoft 365 Defender (Advanced Delivery) operations, and removes the Simulation URLs that earlier versions added. Safe Links policies are not modified. One Exchange Online login prompt will appear."
        "done_wait" = "Done. Please wait 10 minutes for settings to be propagated."
        "step_allowed_senders" = "Allowed Senders"
        "step_transport_rule" = "Transport Rule"
        "step_safe_senders" = "Safe Senders"
        "step_safe_urls" = "Simulation URLs"
        "step_defender" = "Microsoft 365 Defender"
        "step_failed" = "The {0} step did not finish: {1}"
        "steps_failed" = "Steps that did not finish: {0}"
        "run_again" = "Run the script again to finish them. It is safe to repeat: settings that are already in place stay as they are."
        "defender_retired_ips_label" = " - Defender: Remove our former sending IPs from the IP Allow List and Advanced Delivery ({0}): {1} (all other entries are kept)"
        "retired_ips_present" = "The following IPs, which we no longer send from, are still allowed (run _defender-add.ps1 to remove them):"
        "other_entries_kept" = "All other entries were kept, so the configuration itself was not removed."

        # Individual scripts
        "safe_urls_add_intro" = "Simulation URLs to allow are not needed for email simulations, so this script no longer adds any. It only lists the ATTACK Simulator entries that earlier versions added. A login prompt will appear shortly."
        "safe_urls_remove_intro" = "This script will remove the ATTACK Simulator entries that earlier versions added to the Advanced Delivery URL allow list (Simulation URLs). Other entries and Safe Links policies are not modified. A login prompt will appear shortly."
        "safe_urls_check_intro" = "This script will list the ATTACK Simulator entries that earlier versions added to the Advanced Delivery URL allow list (Simulation URLs). A login prompt will appear shortly."
        "allowed_senders_add_intro" = "This script will add the ATTACK Simulator sender domains to the default spam filter policy and remove the landing page domains earlier versions added there. A login prompt will appear shortly."
        "allowed_senders_remove_intro" = "This script will remove ATTACK Simulator domains from the default spam filter policy. A login prompt will appear shortly."
        "allowed_senders_check_intro" = "This script will check ATTACK Simulator domains in the default spam filter policy. A login prompt will appear shortly."
        "defender_add_intro" = "This script will add ATTACK Simulator settings to Microsoft 365 Defender. A login prompt will appear shortly."
        "defender_remove_intro" = "This script will remove ATTACK Simulator settings from Microsoft 365 Defender. A login prompt will appear shortly."
        "defender_check_intro" = "This script will check ATTACK Simulator settings in Microsoft 365 Defender. A login prompt will appear shortly."
        "transport_rule_add_intro" = "This script will add the ATTACK Simulator transport rule. A login prompt will appear shortly."
        "transport_rule_remove_intro" = "This script will remove the ATTACK Simulator transport rule. A login prompt will appear shortly."
        "transport_rule_check_intro" = "This script will check the ATTACK Simulator transport rule. A login prompt will appear shortly."
        "safe_senders_add_intro" = "This script will add the ATTACK Simulator sender domains to the safe senders list for all mailboxes and remove the landing page domains earlier versions added there. A login prompt will appear shortly."
        "safe_senders_remove_intro" = "This script will remove ATTACK Simulator domains from the safe senders list for all mailboxes. A login prompt will appear shortly."
        "safe_senders_check_intro" = "This script will check if ATTACK Simulator domains are in the safe senders list. A login prompt will appear shortly."

        # Registry v4 (2026-11-27): Simulation URLs cleanup, transport rule IPs
        "safe_urls_not_needed" = "Simulation URLs to allow are not needed for email simulations: Microsoft allows their links automatically. Nothing was added."
        "safe_urls_none_found" = "No ATTACK Simulator entries in the Simulation URLs list. Nothing to remove."
        "safe_urls_leftovers" = "Earlier versions of these scripts added these Simulation URLs. They are not needed; remove them with _safe-urls-remove.ps1:"
        "safe_urls_cleanup_label" = " - Simulation URLs: remove the ATTACK Simulator entries that earlier versions added (not needed for email simulations)"
        "sender_cleanup_label" = " - Allowed Senders and Safe Senders: remove the landing page domains that earlier versions added ({0}): {1}"
        "transport_rule_updated" = "The transport rule '{0}' now lists our current sending IPs."
        "transport_rule_ips_ok" = "The transport rule '{0}' lists all our current sending IPs."
        "transport_rule_missing_ips" = "The transport rule '{0}' is missing these sending IPs (run _transport-rule-add.ps1):"
        "transport_rule_extra_ips" = "The transport rule '{0}' lists IPs we no longer send from (run _transport-rule-add.ps1 to update it):"
        "invalid_ip" = "Invalid IP address or range: {0}"

        # Language selection
        "select_language" = "Select language / Seleccione idioma / Selectati limba / Epilogi glossa / Choisissez la langue / Sprache waehlen:"
        "language_options" = "1. English  2. Spanish  3. Romanian  4. Greek  5. French  6. German"
        "invalid_selection" = "Invalid selection. Using English."
    }
    "es" = @{
        # Prompt
        "continue_prompt" = "[?] Desea continuar? (Y/n)"
        "script_stopped" = "Ejecucion del script detenida."

        # Connect
        "module_not_installed" = "El modulo ExchangeOnlineManagement no esta instalado."
        "install_module_prompt" = "Desea instalarlo ahora? (Y/n)"
        "module_required" = "El modulo ExchangeOnlineManagement es necesario. Por favor, instalelo manualmente."

        # Download
        "data_downloaded" = "Datos descargados exitosamente."
        "download_failed" = "Error al descargar datos de {0}. Error: {1}"
        "download_empty" = "La lista descargada esta vacia."
        "downloading_domains" = "Descargando la lista de dominios de ATTACK Simulator..."
        "downloading_ips" = "Descargando la lista de direcciones IP de ATTACK Simulator..."
        "downloading_landing_domains" = "Descargando la lista de dominios de paginas de destino de ATTACK Simulator..."

        # Data/Custom
        "custom_email_domains_prompt" = "[?] Desea agregar dominios de correo personalizados? (y/N)"
        "custom_landing_domains_prompt" = "[?] Desea agregar dominios de paginas de destino personalizados? (y/N)"
        "enter_custom_email_domains" = "Por favor escriba sus dominios de correo personalizados."
        "enter_custom_landing_domains" = "Por favor escriba sus dominios personalizados de paginas de destino."
        "enter_domains_comma_separated" = "Por favor ingrese los dominios personalizados separados por comas."
        "custom_domains_added" = "Dominios personalizados agregados exitosamente."
        "invalid_domain_custom" = "Dominio invalido: {0}"
        "please_try_again" = "Por favor intente de nuevo."

        # Safe URLs
        "removing_url" = "Eliminando {0} de la lista de URLs seguras."

        # Defender
        "updated_connection_filter" = "Se actualizo la politica de filtro de conexion predeterminada con las nuevas IPs permitidas."
        "no_connection_filter" = "No se encontro la politica de filtro de conexion predeterminada."
        "removed_ips_connection_filter" = "Se eliminaron las IPs de ATTACK Simulator de la politica de filtro de conexion predeterminada."
        "missing_ips" = "Las siguientes direcciones IP faltan en la politica de filtro de conexion:"
        "all_ips_added" = "Todas las direcciones IP estan agregadas a la politica de filtro de conexion."
        "existing_simulation_found" = "Simulacion existente encontrada. Actualizando..."
        "no_changes_detected" = "No se detectaron cambios. Omitiendo..."
        "added_ips_domains" = "Se agregaron {0} nuevas IPs y {1} nuevos dominios a la configuracion de simulacion de phishing de terceros."
        "removed_ips_domains" = "Se eliminaron {0} IPs y {1} dominios de la configuracion de simulacion de phishing de terceros."
        "updated_phishing_simulation" = "Configuracion de simulacion de phishing de terceros actualizada exitosamente."
        "no_simulation_found" = "No se encontro simulacion existente. Creando nueva configuracion..."
        "added_phishing_simulation" = "Nueva configuracion de simulacion de phishing de terceros agregada exitosamente."
        "created_phishing_simulation_policy" = "Politica de simulacion de phishing de terceros (PhishSimOverridePolicy) creada."
        "removed_phishing_simulation" = "Configuracion de simulacion de phishing de terceros eliminada exitosamente."
        "no_existing_simulation" = "No se encontro simulacion existente."
        "checking_updates" = "Simulacion existente encontrada. Verificando actualizaciones..."
        "missing_domains_simulation" = "Se encontraron dominios faltantes en la configuracion de simulacion:"
        "all_domains_up_to_date" = "Todos los dominios de correo estan actualizados."
        "missing_ips_simulation" = "Se encontraron IPs faltantes en la configuracion de simulacion:"
        "all_ips_up_to_date" = "Todas las IPs estan actualizadas."
        "adding_defender_settings" = "Agregando configuracion de ATTACK Simulator a Microsoft 365 Defender..."
        "removing_defender_settings" = "Eliminando configuracion de ATTACK Simulator de Microsoft 365 Defender..."
        "checking_defender_settings" = "Verificando configuracion de ATTACK Simulator en Microsoft 365 Defender..."

        # Defender for Endpoint (TiIndicators)
        "graph_module_not_installed" = "El modulo Microsoft.Graph.Security no esta instalado."
        "install_graph_module_prompt" = "Desea instalarlo ahora? (Y/n)"
        "graph_module_required" = "El modulo Microsoft.Graph.Security es necesario. Por favor, instalelo manualmente."
        "connecting_defender_endpoint" = "Conectando a Microsoft Defender para punto de conexion..."
        "connected_defender_endpoint" = "Conectado a Microsoft Defender para punto de conexion."
        "adding_defender_endpoint_indicators" = "Agregando indicadores de ATTACK Simulator a Microsoft Defender para punto de conexion..."
        "removing_defender_endpoint_indicators" = "Eliminando indicadores de ATTACK Simulator de Microsoft Defender para punto de conexion..."
        "checking_defender_endpoint_indicators" = "Verificando indicadores de ATTACK Simulator en Microsoft Defender para punto de conexion..."
        "indicator_added_domain" = "Indicador de permiso agregado para dominio: {0}"
        "indicator_added_ip" = "Indicador de permiso agregado para IP: {0}"
        "indicator_exists_domain" = "El indicador de permiso ya existe para dominio: {0}"
        "indicator_exists_ip" = "El indicador de permiso ya existe para IP: {0}"
        "indicator_removed_domain" = "Indicador de permiso eliminado para dominio: {0}"
        "indicator_removed_ip" = "Indicador de permiso eliminado para IP: {0}"
        "missing_indicators_domains" = "Los siguientes indicadores de dominio faltan en Defender para punto de conexion:"
        "missing_indicators_ips" = "Los siguientes indicadores de IP faltan en Defender para punto de conexion:"
        "all_domain_indicators_present" = "Todos los indicadores de dominio estan presentes en Defender para punto de conexion."
        "all_ip_indicators_present" = "Todos los indicadores de IP estan presentes en Defender para punto de conexion."
        "failed_add_indicator" = "Error al agregar indicador para {0}: {1}"
        "failed_remove_indicator" = "Error al eliminar indicador para {0}: {1}"
        "no_indicators_found" = "No se encontraron indicadores de ATTACK Simulator en Defender para punto de conexion."
        "defender_endpoint_add_intro" = "Este script agregara los dominios e IPs de ATTACK Simulator como indicadores de permiso en Microsoft Defender para punto de conexion. Esto evita los bloqueos de SmartScreen para las URLs de simulacion. Aparecera una solicitud de inicio de sesion en breve."
        "defender_endpoint_remove_intro" = "Este script eliminara los indicadores de permiso de ATTACK Simulator de Microsoft Defender para punto de conexion. Aparecera una solicitud de inicio de sesion en breve."
        "defender_endpoint_check_intro" = "Este script verificara los indicadores de permiso de ATTACK Simulator en Microsoft Defender para punto de conexion. Aparecera una solicitud de inicio de sesion en breve."
        "defender_endpoint_label" = " - Defender para punto de conexion: Agregar indicadores de permiso para {0} dominios y {1} IPs para evitar bloqueos de SmartScreen"

        # Allowed Senders
        "invalid_domain" = "Formato de dominio invalido: {0}"
        "updated_antispam_policy" = "Se actualizo la politica antispam de entrada predeterminada con los nuevos dominios permitidos."
        "no_antispam_policy" = "No se encontro la politica antispam de entrada predeterminada."
        "removing_domains" = "Eliminando dominios: {0}"
        "unexpected_data_type" = "Tipo de dato inesperado en AllowedSenderDomains"
        "missing_domains_antispam" = "Los siguientes dominios de correo faltan en la politica antispam de entrada:"
        "all_domains_added" = "Todos los dominios requeridos estan agregados a la politica antispam de entrada."

        # Transport Rule
        "creating_transport_rule" = "Creando la regla de transporte '{0}'..."
        "transport_rule_created" = "La regla de transporte '{0}' ha sido creada."
        "transport_rule_exists" = "La regla de transporte '{0}' ya existe con nuestras IPs de envio actuales."
        "failed_create_transport_rule" = "Error al crear la regla de transporte '{0}': {1}"
        "transport_rule_not_exist" = "La regla de transporte '{0}' no existe."
        "transport_rule_exists_check" = "La regla de transporte '{0}' existe."
        "removing_transport_rule" = "Eliminando la regla de transporte '{0}'..."
        "transport_rule_removed" = "La regla de transporte '{0}' ha sido eliminada."
        "failed_remove_transport_rule" = "Error al eliminar la regla de transporte '{0}': {1}"

        # Safe Senders
        "domains_added_safe_senders" = "Los siguientes dominios han sido agregados a la lista de remitentes seguros para {0}: {1}"
        "failed_update_safe_senders" = "Error al actualizar remitentes seguros para {0}: {1}"
        "failed_retrieve_mailboxes" = "Error al obtener buzones: {0}"
        "enter_email_check" = "Escriba una direccion de correo para verificar si tiene la configuracion correcta de remitentes seguros."
        "email_prompt" = "Direccion de correo (o presione enter para usar una aleatoria de su cuenta)"
        "using_email" = "Usando direccion de correo: {0}"
        "invalid_email" = "Direccion de correo invalida: {0}"
        "safe_sender_config_for" = "La configuracion de remitentes seguros para {0} es:"
        "safe_sender_config_complete" = "Configuracion de remitentes seguros para {0}."
        "domains_removed_safe_senders" = "Los siguientes dominios han sido eliminados de la lista de remitentes seguros para {0}: {1}"

        # Review
        "script_will_add" = "El script agregara las siguientes configuraciones:"
        "allowed_senders_label" = " - Remitentes Permitidos ({0}): {1}"
        "transport_rule_label" = " - Regla de Transporte: Omitir el filtrado de spam para el correo de nuestras IPs de envio ({0}): {1}"
        "safe_senders_label" = " - Remitentes Seguros ({0}): {1}"
        "defender_ips_label" = " - Defender: Agregar las siguientes IPs a la lista de IPs permitidas ({0}): {1}"
        "defender_email_domains_label" = " - Defender: Dominios de Advanced Delivery, nuestros dominios remitentes y ats.<domain> ({0}): {1}"
        "review_confirm" = "Por favor revise la configuracion y confirme"

        # Whitelist
        "whitelist_intro" = "Este script agregara ATTACK Simulator a la lista blanca de Office 365. Combina las operaciones de regla de transporte, remitentes seguros, remitentes permitidos y Microsoft 365 Defender (Advanced Delivery), y elimina las Simulation URLs que agregaron las versiones anteriores. Las politicas de Safe Links no se modifican. Aparecera una sola solicitud de inicio de sesion de Exchange Online."
        "done_wait" = "Listo. Por favor espere 10 minutos para que la configuracion se propague."
        "step_allowed_senders" = "Remitentes Permitidos"
        "step_transport_rule" = "Regla de Transporte"
        "step_safe_senders" = "Remitentes Seguros"
        "step_safe_urls" = "Simulation URLs"
        "step_defender" = "Microsoft 365 Defender"
        "step_failed" = "El paso {0} no se pudo completar: {1}"
        "steps_failed" = "Pasos que no se pudieron completar: {0}"
        "run_again" = "Ejecute el script de nuevo para completarlos. Es seguro repetirlo: la configuracion que ya esta aplicada se mantiene igual."
        "defender_retired_ips_label" = " - Defender: Eliminar nuestras antiguas IPs de envio de la lista de IPs permitidas y de Advanced Delivery ({0}): {1} (todas las demas entradas se mantienen)"
        "retired_ips_present" = "Las siguientes IPs, desde las que ya no enviamos, siguen permitidas (ejecute _defender-add.ps1 para eliminarlas):"
        "other_entries_kept" = "Todas las demas entradas se mantuvieron, por lo que la configuracion no se ha eliminado."

        # Individual scripts
        "safe_urls_add_intro" = "Las Simulation URLs to allow no son necesarias para las simulaciones por correo, por lo que este script ya no agrega ninguna. Solo muestra las entradas de ATTACK Simulator que agregaron las versiones anteriores. Aparecera una solicitud de inicio de sesion en breve."
        "safe_urls_remove_intro" = "Este script eliminara las entradas de ATTACK Simulator que las versiones anteriores agregaron a la lista de URLs permitidas de Advanced Delivery (Simulation URLs). Las otras entradas y las politicas de Safe Links no se modifican. Aparecera una solicitud de inicio de sesion en breve."
        "safe_urls_check_intro" = "Este script mostrara las entradas de ATTACK Simulator que las versiones anteriores agregaron a la lista de URLs permitidas de Advanced Delivery (Simulation URLs). Aparecera una solicitud de inicio de sesion en breve."
        "allowed_senders_add_intro" = "Este script agregara los dominios remitentes de ATTACK Simulator a la politica de filtro de spam predeterminada y eliminara los dominios de paginas de destino que agregaron las versiones anteriores. Aparecera una solicitud de inicio de sesion en breve."
        "allowed_senders_remove_intro" = "Este script eliminara los dominios de ATTACK Simulator de la politica de filtro de spam predeterminada. Aparecera una solicitud de inicio de sesion en breve."
        "allowed_senders_check_intro" = "Este script verificara los dominios de ATTACK Simulator en la politica de filtro de spam predeterminada. Aparecera una solicitud de inicio de sesion en breve."
        "defender_add_intro" = "Este script agregara la configuracion de ATTACK Simulator a Microsoft 365 Defender. Aparecera una solicitud de inicio de sesion en breve."
        "defender_remove_intro" = "Este script eliminara la configuracion de ATTACK Simulator de Microsoft 365 Defender. Aparecera una solicitud de inicio de sesion en breve."
        "defender_check_intro" = "Este script verificara la configuracion de ATTACK Simulator en Microsoft 365 Defender. Aparecera una solicitud de inicio de sesion en breve."
        "transport_rule_add_intro" = "Este script agregara la regla de transporte de ATTACK Simulator. Aparecera una solicitud de inicio de sesion en breve."
        "transport_rule_remove_intro" = "Este script eliminara la regla de transporte de ATTACK Simulator. Aparecera una solicitud de inicio de sesion en breve."
        "transport_rule_check_intro" = "Este script verificara la regla de transporte de ATTACK Simulator. Aparecera una solicitud de inicio de sesion en breve."
        "safe_senders_add_intro" = "Este script agregara los dominios remitentes de ATTACK Simulator a la lista de remitentes seguros de todos los buzones y eliminara los dominios de paginas de destino que agregaron las versiones anteriores. Aparecera una solicitud de inicio de sesion en breve."
        "safe_senders_remove_intro" = "Este script eliminara los dominios de ATTACK Simulator de la lista de remitentes seguros para todos los buzones. Aparecera una solicitud de inicio de sesion en breve."
        "safe_senders_check_intro" = "Este script verificara si los dominios de ATTACK Simulator estan en la lista de remitentes seguros. Aparecera una solicitud de inicio de sesion en breve."

        # Registry v4 (2026-11-27): Simulation URLs cleanup, transport rule IPs
        "safe_urls_not_needed" = "Las Simulation URLs to allow no son necesarias para las simulaciones por correo: Microsoft permite sus enlaces automaticamente. No se agrego nada."
        "safe_urls_none_found" = "No hay entradas de ATTACK Simulator en la lista de Simulation URLs. No hay nada que eliminar."
        "safe_urls_leftovers" = "Las versiones anteriores de estos scripts agregaron estas Simulation URLs. No son necesarias; eliminelas con _safe-urls-remove.ps1:"
        "safe_urls_cleanup_label" = " - Simulation URLs: Eliminar las entradas de ATTACK Simulator que agregaron las versiones anteriores (no son necesarias para las simulaciones por correo)"
        "sender_cleanup_label" = " - Remitentes Permitidos y Remitentes Seguros: eliminar los dominios de paginas de destino que agregaron las versiones anteriores ({0}): {1}"
        "transport_rule_updated" = "La regla de transporte '{0}' ahora incluye nuestras IPs de envio actuales."
        "transport_rule_ips_ok" = "La regla de transporte '{0}' incluye todas nuestras IPs de envio actuales."
        "transport_rule_missing_ips" = "A la regla de transporte '{0}' le faltan estas IPs de envio (ejecute _transport-rule-add.ps1):"
        "transport_rule_extra_ips" = "La regla de transporte '{0}' incluye IPs desde las que ya no enviamos (ejecute _transport-rule-add.ps1 para actualizarla):"
        "invalid_ip" = "Direccion IP o rango invalido: {0}"

        # Language selection
        "select_language" = "Select language / Seleccione idioma / Selectati limba / Epilogi glossa / Choisissez la langue / Sprache waehlen:"
        "language_options" = "1. English  2. Spanish  3. Romanian  4. Greek  5. French  6. German"
        "invalid_selection" = "Seleccion invalida. Usando ingles."
    }
    "ro" = @{
        # Prompt
        "continue_prompt" = "[?] Doriti sa continuati? (Y/n)"
        "script_stopped" = "Executia scriptului a fost oprita."

        # Connect
        "module_not_installed" = "Modulul ExchangeOnlineManagement nu este instalat."
        "install_module_prompt" = "Doriti sa il instalati acum? (Y/n)"
        "module_required" = "Modulul ExchangeOnlineManagement este necesar. Va rugam sa il instalati manual."

        # Download
        "data_downloaded" = "Datele au fost descarcate cu succes."
        "download_failed" = "Eroare la descarcarea datelor de la {0}. Eroare: {1}"
        "download_empty" = "Lista descarcata este goala."
        "downloading_domains" = "Se descarca lista de domenii de la ATTACK Simulator..."
        "downloading_ips" = "Se descarca lista de adrese IP de la ATTACK Simulator..."
        "downloading_landing_domains" = "Se descarca lista de domenii pentru pagini de destinatie de la ATTACK Simulator..."

        # Data/Custom
        "custom_email_domains_prompt" = "[?] Doriti sa adaugati domenii de email personalizate? (y/N)"
        "custom_landing_domains_prompt" = "[?] Doriti sa adaugati domenii personalizate pentru pagini de destinatie? (y/N)"
        "enter_custom_email_domains" = "Va rugam introduceti domeniile de email personalizate."
        "enter_custom_landing_domains" = "Va rugam introduceti domeniile personalizate pentru pagini de destinatie."
        "enter_domains_comma_separated" = "Va rugam introduceti domeniile personalizate separate prin virgula."
        "custom_domains_added" = "Domeniile personalizate au fost adaugate cu succes."
        "invalid_domain_custom" = "Domeniu invalid: {0}"
        "please_try_again" = "Va rugam incercati din nou."

        # Safe URLs
        "removing_url" = "Se elimina {0} din lista de URL-uri sigure."

        # Defender
        "updated_connection_filter" = "Politica de filtrare a conexiunii implicita a fost actualizata cu noile IP-uri permise."
        "no_connection_filter" = "Nu s-a gasit politica de filtrare a conexiunii implicita."
        "removed_ips_connection_filter" = "IP-urile ATTACK Simulator au fost eliminate din politica de filtrare a conexiunii implicita."
        "missing_ips" = "Urmatoarele adrese IP lipsesc din politica de filtrare a conexiunii:"
        "all_ips_added" = "Toate adresele IP sunt adaugate in politica de filtrare a conexiunii."
        "existing_simulation_found" = "Simulare existenta gasita. Se actualizeaza..."
        "no_changes_detected" = "Nu s-au detectat modificari. Se omite..."
        "added_ips_domains" = "S-au adaugat {0} IP-uri noi si {1} domenii noi in configuratia de simulare phishing terta parte."
        "removed_ips_domains" = "S-au eliminat {0} IP-uri si {1} domenii din configuratia de simulare phishing terta parte."
        "updated_phishing_simulation" = "Configuratia de simulare phishing terta parte a fost actualizata cu succes."
        "no_simulation_found" = "Nu s-a gasit simulare existenta. Se creeaza configuratie noua..."
        "added_phishing_simulation" = "Configuratia noua de simulare phishing terta parte a fost adaugata cu succes."
        "created_phishing_simulation_policy" = "Politica de simulare phishing terta parte (PhishSimOverridePolicy) a fost creata."
        "removed_phishing_simulation" = "Configuratia de simulare phishing terta parte a fost eliminata cu succes."
        "no_existing_simulation" = "Nu s-a gasit simulare existenta."
        "checking_updates" = "Simulare existenta gasita. Se verifica actualizarile..."
        "missing_domains_simulation" = "S-au gasit domenii lipsa in configuratia de simulare:"
        "all_domains_up_to_date" = "Toate domeniile de email sunt actualizate."
        "missing_ips_simulation" = "S-au gasit IP-uri lipsa in configuratia de simulare:"
        "all_ips_up_to_date" = "Toate IP-urile sunt actualizate."
        "adding_defender_settings" = "Se adauga setarile ATTACK Simulator in Microsoft 365 Defender..."
        "removing_defender_settings" = "Se elimina setarile ATTACK Simulator din Microsoft 365 Defender..."
        "checking_defender_settings" = "Se verifica setarile ATTACK Simulator in Microsoft 365 Defender..."

        # Defender for Endpoint (TiIndicators)
        "graph_module_not_installed" = "Modulul Microsoft.Graph.Security nu este instalat."
        "install_graph_module_prompt" = "Doriti sa il instalati acum? (Y/n)"
        "graph_module_required" = "Modulul Microsoft.Graph.Security este necesar. Va rugam sa il instalati manual."
        "connecting_defender_endpoint" = "Se conecteaza la Microsoft Defender pentru Endpoint..."
        "connected_defender_endpoint" = "Conectat la Microsoft Defender pentru Endpoint."
        "adding_defender_endpoint_indicators" = "Se adauga indicatorii ATTACK Simulator in Microsoft Defender pentru Endpoint..."
        "removing_defender_endpoint_indicators" = "Se elimina indicatorii ATTACK Simulator din Microsoft Defender pentru Endpoint..."
        "checking_defender_endpoint_indicators" = "Se verifica indicatorii ATTACK Simulator in Microsoft Defender pentru Endpoint..."
        "indicator_added_domain" = "Indicator de permitere adaugat pentru domeniu: {0}"
        "indicator_added_ip" = "Indicator de permitere adaugat pentru IP: {0}"
        "indicator_exists_domain" = "Indicatorul de permitere exista deja pentru domeniu: {0}"
        "indicator_exists_ip" = "Indicatorul de permitere exista deja pentru IP: {0}"
        "indicator_removed_domain" = "Indicator de permitere eliminat pentru domeniu: {0}"
        "indicator_removed_ip" = "Indicator de permitere eliminat pentru IP: {0}"
        "missing_indicators_domains" = "Urmatorii indicatori de domeniu lipsesc din Defender pentru Endpoint:"
        "missing_indicators_ips" = "Urmatorii indicatori de IP lipsesc din Defender pentru Endpoint:"
        "all_domain_indicators_present" = "Toti indicatorii de domeniu sunt prezenti in Defender pentru Endpoint."
        "all_ip_indicators_present" = "Toti indicatorii de IP sunt prezenti in Defender pentru Endpoint."
        "failed_add_indicator" = "Eroare la adaugarea indicatorului pentru {0}: {1}"
        "failed_remove_indicator" = "Eroare la eliminarea indicatorului pentru {0}: {1}"
        "no_indicators_found" = "Nu s-au gasit indicatori ATTACK Simulator in Defender pentru Endpoint."
        "defender_endpoint_add_intro" = "Acest script va adauga domeniile si IP-urile ATTACK Simulator ca indicatori de permitere in Microsoft Defender pentru Endpoint. Aceasta previne blocarile SmartScreen pentru URL-urile de simulare. O cerere de autentificare va aparea in curand."
        "defender_endpoint_remove_intro" = "Acest script va elimina indicatorii de permitere ATTACK Simulator din Microsoft Defender pentru Endpoint. O cerere de autentificare va aparea in curand."
        "defender_endpoint_check_intro" = "Acest script va verifica indicatorii de permitere ATTACK Simulator in Microsoft Defender pentru Endpoint. O cerere de autentificare va aparea in curand."
        "defender_endpoint_label" = " - Defender pentru Endpoint: Adaugare indicatori de permitere pentru {0} domenii si {1} IP-uri pentru a preveni blocarile SmartScreen"

        # Allowed Senders
        "invalid_domain" = "Format de domeniu invalid: {0}"
        "updated_antispam_policy" = "Politica antispam de intrare implicita a fost actualizata cu noile domenii permise."
        "no_antispam_policy" = "Nu s-a gasit politica antispam de intrare implicita."
        "removing_domains" = "Se elimina domeniile: {0}"
        "unexpected_data_type" = "Tip de date neasteptat in AllowedSenderDomains"
        "missing_domains_antispam" = "Urmatoarele domenii de email lipsesc din politica antispam de intrare:"
        "all_domains_added" = "Toate domeniile necesare sunt adaugate in politica antispam de intrare."

        # Transport Rule
        "creating_transport_rule" = "Se creeaza regula de transport '{0}'..."
        "transport_rule_created" = "Regula de transport '{0}' a fost creata."
        "transport_rule_exists" = "Regula de transport '{0}' exista deja si contine IP-urile noastre de trimitere actuale."
        "failed_create_transport_rule" = "Eroare la crearea regulii de transport '{0}': {1}"
        "transport_rule_not_exist" = "Regula de transport '{0}' nu exista."
        "transport_rule_exists_check" = "Regula de transport '{0}' exista."
        "removing_transport_rule" = "Se elimina regula de transport '{0}'..."
        "transport_rule_removed" = "Regula de transport '{0}' a fost eliminata."
        "failed_remove_transport_rule" = "Eroare la eliminarea regulii de transport '{0}': {1}"

        # Safe Senders
        "domains_added_safe_senders" = "Urmatoarele domenii au fost adaugate in lista de expeditori siguri pentru {0}: {1}"
        "failed_update_safe_senders" = "Eroare la actualizarea expeditorilor siguri pentru {0}: {1}"
        "failed_retrieve_mailboxes" = "Eroare la obtinerea cutiilor postale: {0}"
        "enter_email_check" = "Introduceti o adresa de email pentru a verifica daca are configuratia corecta de expeditori siguri."
        "email_prompt" = "Adresa de email (sau apasati enter pentru a folosi una aleatoare din contul dvs)"
        "using_email" = "Se foloseste adresa de email: {0}"
        "invalid_email" = "Adresa de email invalida: {0}"
        "safe_sender_config_for" = "Configuratia expeditorilor siguri pentru {0} este:"
        "safe_sender_config_complete" = "Configuratia expeditorilor siguri pentru {0}."
        "domains_removed_safe_senders" = "Urmatoarele domenii au fost eliminate din lista de expeditori siguri pentru {0}: {1}"

        # Review
        "script_will_add" = "Scriptul va adauga urmatoarele setari:"
        "allowed_senders_label" = " - Expeditori Permisi ({0}): {1}"
        "transport_rule_label" = " - Regula de Transport: Ocolire filtrare spam pentru emailurile de pe IP-urile noastre de trimitere ({0}): {1}"
        "safe_senders_label" = " - Expeditori Siguri ({0}): {1}"
        "defender_ips_label" = " - Defender: Adaugare urmatoarele IP-uri in lista de IP-uri permise ({0}): {1}"
        "defender_email_domains_label" = " - Defender: Domenii Advanced Delivery, domeniile noastre de expeditor si ats.<domain> ({0}): {1}"
        "review_confirm" = "Va rugam sa revizuiti setarile si sa confirmati"

        # Whitelist
        "whitelist_intro" = "Acest script va adauga ATTACK Simulator in lista alba Office 365. Combina operatiunile pentru regula de transport, expeditorii siguri, expeditorii permisi si Microsoft 365 Defender (Advanced Delivery) si elimina Simulation URLs adaugate de versiunile anterioare. Politicile Safe Links nu sunt modificate. Va aparea o singura cerere de autentificare Exchange Online."
        "done_wait" = "Gata. Va rugam asteptati 10 minute pentru propagarea setarilor."
        "step_allowed_senders" = "Expeditori Permisi"
        "step_transport_rule" = "Regula de Transport"
        "step_safe_senders" = "Expeditori Siguri"
        "step_safe_urls" = "Simulation URLs"
        "step_defender" = "Microsoft 365 Defender"
        "step_failed" = "Pasul '{0}' nu s-a terminat: {1}"
        "steps_failed" = "Pasi care nu s-au terminat: {0}"
        "run_again" = "Rulati scriptul din nou pentru a-i termina. Poate fi repetat fara risc: setarile deja aplicate raman neschimbate."
        "defender_retired_ips_label" = " - Defender: Eliminare fostele noastre IP-uri de trimitere din lista de IP-uri permise si din Advanced Delivery ({0}): {1} (toate celelalte intrari raman neschimbate)"
        "retired_ips_present" = "Urmatoarele IP-uri de pe care nu mai trimitem sunt inca permise (rulati _defender-add.ps1 pentru a le elimina):"
        "other_entries_kept" = "Toate celelalte intrari au fost pastrate, deci configuratia propriu-zisa nu a fost eliminata."

        # Individual scripts
        "safe_urls_add_intro" = "Simulation URLs to allow nu sunt necesare pentru simularile prin email, asa ca acest script nu mai adauga niciun URL. Afiseaza doar intrarile ATTACK Simulator adaugate de versiunile anterioare. O cerere de autentificare va aparea in curand."
        "safe_urls_remove_intro" = "Acest script va elimina intrarile ATTACK Simulator pe care versiunile anterioare le-au adaugat in lista de URL-uri permise din Advanced Delivery (Simulation URLs). Celelalte intrari si politicile Safe Links nu sunt modificate. O cerere de autentificare va aparea in curand."
        "safe_urls_check_intro" = "Acest script va afisa intrarile ATTACK Simulator pe care versiunile anterioare le-au adaugat in lista de URL-uri permise din Advanced Delivery (Simulation URLs). O cerere de autentificare va aparea in curand."
        "allowed_senders_add_intro" = "Acest script va adauga domeniile de expeditor ATTACK Simulator in politica implicita de filtrare spam si va elimina domeniile paginilor de destinatie adaugate de versiunile anterioare. O cerere de autentificare va aparea in curand."
        "allowed_senders_remove_intro" = "Acest script va elimina domeniile ATTACK Simulator din politica implicita de filtrare spam. O cerere de autentificare va aparea in curand."
        "allowed_senders_check_intro" = "Acest script va verifica domeniile ATTACK Simulator in politica implicita de filtrare spam. O cerere de autentificare va aparea in curand."
        "defender_add_intro" = "Acest script va adauga setarile ATTACK Simulator in Microsoft 365 Defender. O cerere de autentificare va aparea in curand."
        "defender_remove_intro" = "Acest script va elimina setarile ATTACK Simulator din Microsoft 365 Defender. O cerere de autentificare va aparea in curand."
        "defender_check_intro" = "Acest script va verifica setarile ATTACK Simulator in Microsoft 365 Defender. O cerere de autentificare va aparea in curand."
        "transport_rule_add_intro" = "Acest script va adauga regula de transport ATTACK Simulator. O cerere de autentificare va aparea in curand."
        "transport_rule_remove_intro" = "Acest script va elimina regula de transport ATTACK Simulator. O cerere de autentificare va aparea in curand."
        "transport_rule_check_intro" = "Acest script va verifica regula de transport ATTACK Simulator. O cerere de autentificare va aparea in curand."
        "safe_senders_add_intro" = "Acest script va adauga domeniile de expeditor ATTACK Simulator in lista de expeditori siguri a tuturor cutiilor postale si va elimina domeniile paginilor de destinatie adaugate de versiunile anterioare. O cerere de autentificare va aparea in curand."
        "safe_senders_remove_intro" = "Acest script va elimina domeniile ATTACK Simulator din lista de expeditori siguri pentru toate cutiile postale. O cerere de autentificare va aparea in curand."
        "safe_senders_check_intro" = "Acest script va verifica daca domeniile ATTACK Simulator sunt in lista de expeditori siguri. O cerere de autentificare va aparea in curand."

        # Registry v4 (2026-11-27): Simulation URLs cleanup, transport rule IPs
        "safe_urls_not_needed" = "Simulation URLs to allow nu sunt necesare pentru simularile prin email: Microsoft permite automat linkurile din aceste simulari. Nu s-a adaugat nimic."
        "safe_urls_none_found" = "Nu exista intrari ATTACK Simulator in lista Simulation URLs. Nu este nimic de eliminat."
        "safe_urls_leftovers" = "Versiunile anterioare ale acestor scripturi au adaugat aceste Simulation URLs. Nu sunt necesare; eliminati-le cu _safe-urls-remove.ps1:"
        "safe_urls_cleanup_label" = " - Simulation URLs: Eliminare intrari ATTACK Simulator adaugate de versiunile anterioare (nu sunt necesare pentru simularile prin email)"
        "sender_cleanup_label" = " - Expeditori Permisi si Expeditori Siguri: eliminare domenii pagini de destinatie adaugate de versiunile anterioare ({0}): {1}"
        "transport_rule_updated" = "Regula de transport '{0}' contine acum IP-urile noastre de trimitere actuale."
        "transport_rule_ips_ok" = "Regula de transport '{0}' contine toate IP-urile noastre de trimitere actuale."
        "transport_rule_missing_ips" = "Urmatoarele IP-uri de trimitere lipsesc din regula de transport '{0}' (rulati _transport-rule-add.ps1):"
        "transport_rule_extra_ips" = "Regula de transport '{0}' contine IP-uri de pe care nu mai trimitem (rulati _transport-rule-add.ps1 pentru a o actualiza):"
        "invalid_ip" = "Adresa IP sau intervalul IP este invalid: {0}"

        # Language selection
        "select_language" = "Select language / Seleccione idioma / Selectati limba / Epilogi glossa / Choisissez la langue / Sprache waehlen:"
        "language_options" = "1. English  2. Spanish  3. Romanian  4. Greek  5. French  6. German"
        "invalid_selection" = "Selectie invalida. Se foloseste engleza."
    }
    "el" = @{
        # Prompt
        "continue_prompt" = "[?] Thelete na synechisete? (Y/n)"
        "script_stopped" = "I ektelesi tou script stamatise."

        # Connect
        "module_not_installed" = "To arthro ExchangeOnlineManagement den einai egkatestimeno."
        "install_module_prompt" = "Thelete na to egkatastisete tora? (Y/n)"
        "module_required" = "To arthro ExchangeOnlineManagement einai aparaitito. Parakalw egkatastiste to cheirokinta."

        # Download
        "data_downloaded" = "Ta dedomena katevikan me epitychia."
        "download_failed" = "Apotychian i lipsi dedomenon apo {0}. Sfalma: {1}"
        "download_empty" = "I lista pou lifthike einai keni."
        "downloading_domains" = "Lipsi listas domains apo to ATTACK Simulator..."
        "downloading_ips" = "Lipsi listas diefthynseon IP apo to ATTACK Simulator..."
        "downloading_landing_domains" = "Lipsi listas domains selidon proorismou apo to ATTACK Simulator..."

        # Data/Custom
        "custom_email_domains_prompt" = "[?] Thelete na prosthesete prosarmosyena domains email? (y/N)"
        "custom_landing_domains_prompt" = "[?] Thelete na prosthesete prosarmosyena domains selidon proorismou? (y/N)"
        "enter_custom_email_domains" = "Parakalw pliktrologiste ta prosarmosyena domains email sas."
        "enter_custom_landing_domains" = "Parakalw pliktrologiste ta prosarmosyena domains selidon proorismou sas."
        "enter_domains_comma_separated" = "Parakalw eisagete ta prosarmosyena domains chorismena me kommata."
        "custom_domains_added" = "Ta prosarmosyena domains prostethikan me epitychia."
        "invalid_domain_custom" = "Mi egkyro domain: {0}"
        "please_try_again" = "Parakalw prospathiste xana."

        # Safe URLs
        "removing_url" = "Afaireitai {0} apo ti lista asfalon URL."

        # Defender
        "updated_connection_filter" = "I proepilegmeni politiki filtrou syndesis enimerothike me tis nees epitrepomenes IP."
        "no_connection_filter" = "Den vrethike proepilegmeni politiki filtrou syndesis."
        "removed_ips_connection_filter" = "Oi IP tou ATTACK Simulator afairethikan apo tin proepilegmeni politiki filtrou syndesis."
        "missing_ips" = "Oi akoluthes diefthynseis IP leipoun apo tin politiki filtrou syndesis:"
        "all_ips_added" = "Oles oi diefthynseis IP echoun prostethei stin politiki filtrou syndesis."
        "existing_simulation_found" = "Vrethike yparkousa prosomoiosi. Enimerosi..."
        "no_changes_detected" = "Den anichneuthikan allages. Paraleipsi..."
        "added_ips_domains" = "Prostethikan {0} nees IP kai {1} nea domains stin diamorfosi prosomoiosis phishing tritou merous."
        "removed_ips_domains" = "Afairethikan {0} IP kai {1} domains apo tin diamorfosi prosomoiosis phishing tritou merous."
        "updated_phishing_simulation" = "I diamorfosi prosomoiosis phishing tritou merous enimerothike me epitychia."
        "no_simulation_found" = "Den vrethike yparkousa prosomoiosi. Dimiourgia neas diamorfosis..."
        "added_phishing_simulation" = "I nea diamorfosi prosomoiosis phishing tritou merous prostethike me epitychia."
        "created_phishing_simulation_policy" = "I politiki prosomoiosis phishing tritou merous (PhishSimOverridePolicy) dimiourgithike."
        "removed_phishing_simulation" = "I diamorfosi prosomoiosis phishing tritou merous afairethike me epitychia."
        "no_existing_simulation" = "Den vrethike yparkousa prosomoiosi."
        "checking_updates" = "Vrethike yparkousa prosomoiosi. Elegchos enimerseon..."
        "missing_domains_simulation" = "Vrethikan domains pou leipoun sti diamorfosi prosomoiosis:"
        "all_domains_up_to_date" = "Ola ta domains email einai enimeromena."
        "missing_ips_simulation" = "Vrethikan IP pou leipoun sti diamorfosi prosomoiosis:"
        "all_ips_up_to_date" = "Oles oi IP einai enimeromenoi."
        "adding_defender_settings" = "Prostithentai oi rythmiseis ATTACK Simulator sto Microsoft 365 Defender..."
        "removing_defender_settings" = "Afairountai oi rythmiseis ATTACK Simulator apo to Microsoft 365 Defender..."
        "checking_defender_settings" = "Elegchos rythmiseon ATTACK Simulator sto Microsoft 365 Defender..."

        # Defender for Endpoint (TiIndicators)
        "graph_module_not_installed" = "To arthro Microsoft.Graph.Security den einai egkatestimeno."
        "install_graph_module_prompt" = "Thelete na to egkatastisete tora? (Y/n)"
        "graph_module_required" = "To arthro Microsoft.Graph.Security einai aparaitito. Parakalw egkatastiste to cheirokinta."
        "connecting_defender_endpoint" = "Syndesi sto Microsoft Defender gia Endpoint..."
        "connected_defender_endpoint" = "Syndethike sto Microsoft Defender gia Endpoint."
        "adding_defender_endpoint_indicators" = "Prostithentai oi deiktes ATTACK Simulator sto Microsoft Defender gia Endpoint..."
        "removing_defender_endpoint_indicators" = "Afairountai oi deiktes ATTACK Simulator apo to Microsoft Defender gia Endpoint..."
        "checking_defender_endpoint_indicators" = "Elegchos deikton ATTACK Simulator sto Microsoft Defender gia Endpoint..."
        "indicator_added_domain" = "Prostethike deiktis epitropis gia domain: {0}"
        "indicator_added_ip" = "Prostethike deiktis epitropis gia IP: {0}"
        "indicator_exists_domain" = "O deiktis epitropis yparchi idi gia domain: {0}"
        "indicator_exists_ip" = "O deiktis epitropis yparchi idi gia IP: {0}"
        "indicator_removed_domain" = "Afairethike deiktis epitropis gia domain: {0}"
        "indicator_removed_ip" = "Afairethike deiktis epitropis gia IP: {0}"
        "missing_indicators_domains" = "Oi akolouthoi deiktes domain leipoun apo to Defender gia Endpoint:"
        "missing_indicators_ips" = "Oi akolouthoi deiktes IP leipoun apo to Defender gia Endpoint:"
        "all_domain_indicators_present" = "Oloi oi deiktes domain einai parontes sto Defender gia Endpoint."
        "all_ip_indicators_present" = "Oloi oi deiktes IP einai parontes sto Defender gia Endpoint."
        "failed_add_indicator" = "Apotychian i prosthiki deikti gia {0}: {1}"
        "failed_remove_indicator" = "Apotychian i afairesi deikti gia {0}: {1}"
        "no_indicators_found" = "Den vrethikan deiktes ATTACK Simulator sto Defender gia Endpoint."
        "defender_endpoint_add_intro" = "Afto to script tha prosthesei ta domains kai IPs tou ATTACK Simulator os deiktes epitropis sto Microsoft Defender gia Endpoint. Afto apotreptei ta fragmata SmartScreen gia tis URL prosomoiosis. Mia aitisi syndesis tha emfanistei syntoma."
        "defender_endpoint_remove_intro" = "Afto to script tha afairesei tous deiktes epitropis ATTACK Simulator apo to Microsoft Defender gia Endpoint. Mia aitisi syndesis tha emfanistei syntoma."
        "defender_endpoint_check_intro" = "Afto to script tha elegxei tous deiktes epitropis ATTACK Simulator sto Microsoft Defender gia Endpoint. Mia aitisi syndesis tha emfanistei syntoma."
        "defender_endpoint_label" = " - Defender gia Endpoint: Prosthiki deikton epitropis gia {0} domains kai {1} IPs gia apotropi fragmaton SmartScreen"

        # Allowed Senders
        "invalid_domain" = "Mi egkyri morfi domain: {0}"
        "updated_antispam_policy" = "I proepilegmeni politiki antispam eiserchomonon enimerothike me ta nea epitrepomena domains."
        "no_antispam_policy" = "Den vrethike proepilegmeni politiki antispam eiserchomonon."
        "removing_domains" = "Afairountai ta domains: {0}"
        "unexpected_data_type" = "Mi anamenomenos typos dedomenon sto AllowedSenderDomains"
        "missing_domains_antispam" = "Ta akoloutha domains email leipoun apo tin politiki antispam eiserchomonon:"
        "all_domains_added" = "Ola ta apaitoumena domains echoun prostethei stin politiki antispam eiserchomonon."

        # Transport Rule
        "creating_transport_rule" = "Dimiourgeitai o kanonas metaforas '{0}'..."
        "transport_rule_created" = "O kanonas metaforas '{0}' dimiourgithike."
        "transport_rule_exists" = "O kanonas metaforas '{0}' yparchei idi me tis trechouses IP apostolis mas."
        "failed_create_transport_rule" = "Apotychian i dimiourgia tou kanona metaforas '{0}': {1}"
        "transport_rule_not_exist" = "O kanonas metaforas '{0}' den yparchi."
        "transport_rule_exists_check" = "O kanonas metaforas '{0}' yparchi."
        "removing_transport_rule" = "Afaireitai o kanonas metaforas '{0}'..."
        "transport_rule_removed" = "O kanonas metaforas '{0}' afairethike."
        "failed_remove_transport_rule" = "Apotychian i afairesi tou kanona metaforas '{0}': {1}"

        # Safe Senders
        "domains_added_safe_senders" = "Ta akoloutha domains prostethikan sti lista asfalon apostoleon gia {0}: {1}"
        "failed_update_safe_senders" = "Apotychian i enimerosi asfalon apostoleon gia {0}: {1}"
        "failed_retrieve_mailboxes" = "Apotychian i anaktisi grammatokivotion: {0}"
        "enter_email_check" = "Pliktrologiste mia diefthynsi email gia na elegxete an echei ti sosti diamorfosi asfalon apostoleon."
        "email_prompt" = "Diefthynsi email (i patiste enter gia na chrisimpoiisete mia tychaia apo to logariasmo sas)"
        "using_email" = "Chrisimopoieitai i diefthynsi email: {0}"
        "invalid_email" = "Mi egkyri diefthynsi email: {0}"
        "safe_sender_config_for" = "I diamorfosi asfalon apostoleon gia {0} einai:"
        "safe_sender_config_complete" = "Diamorfosi asfalon apostoleon gia {0}."
        "domains_removed_safe_senders" = "Ta akoloutha domains afairethikan apo ti lista asfalon apostoleon gia {0}: {1}"

        # Review
        "script_will_add" = "To script tha prosthesei tis akoulouthes rythmiseis:"
        "allowed_senders_label" = " - Epitrepomenoi Apostoleis ({0}): {1}"
        "transport_rule_label" = " - Kanonas Metaforas: Parakampsi tou filtrou spam gia tin allilografia apo tis IP apostolis mas ({0}): {1}"
        "safe_senders_label" = " - Asfaleis Apostoleis ({0}): {1}"
        "defender_ips_label" = " - Defender: Prosthiki ton akolouthon IP sti lista epitrepomenon IP ({0}): {1}"
        "defender_email_domains_label" = " - Defender: Domains sto Advanced Delivery, ta domains apostolea mas kai to ats.<domain> ({0}): {1}"
        "review_confirm" = "Parakalw elegxte tis rythmiseis kai epibebaioste"

        # Whitelist
        "whitelist_intro" = "Afto to script tha prosthesei to ATTACK Simulator sti leuki lista tou Office 365. Syndyazei tis energeies gia ton kanona metaforas, tous asfaleis apostoleis, tous epitrepomenous apostoleis kai to Microsoft 365 Defender (Advanced Delivery). Afairei episis ta Simulation URLs pou prosthesan proigoumenes ekdoseis. Oi politikes Safe Links den tropopoiountai. Tha emfanistei mia aitisi syndesis Exchange Online."
        "done_wait" = "Oloklirothike. Parakalw permenete 10 lepta gia na diadothoun oi rythmiseis."
        "step_allowed_senders" = "Epitrepomenoi Apostoleis"
        "step_transport_rule" = "Kanonas Metaforas"
        "step_safe_senders" = "Asfaleis Apostoleis"
        "step_safe_urls" = "Simulation URLs"
        "step_defender" = "Microsoft 365 Defender"
        "step_failed" = "To vima '{0}' den oloklirothike: {1}"
        "steps_failed" = "Vimata pou den oloklirothikan: {0}"
        "run_again" = "Ekteleste xana to script gia na oloklirothoun. Einai asfales na epanalifthei: oi rythmiseis pou yparchoun idi menoun opos einai."
        "defender_retired_ips_label" = " - Defender: Afairesi ton palion IP apostolis mas apo ti lista epitrepomenon IP kai apo to Advanced Delivery ({0}): {1} (oles oi alles kataxoriseis paramenoun)"
        "retired_ips_present" = "Oi akolouthes IP, apo tis opoies den stelnoume pleon, einai akoma epitrepomenes (ekteleste to _defender-add.ps1 gia na afairethoun):"
        "other_entries_kept" = "Oles oi alles kataxoriseis diatirithikan, opote i diamorfosi den afairethike."

        # Individual scripts
        "safe_urls_add_intro" = "Ta Simulation URLs to allow den chreiazontai gia tis prosomoioseis email, opote afto to script den prosthetei pleon kanena. Emfanizei mono tis kataxoriseis tou ATTACK Simulator pou prosthesan proigoumenes ekdoseis. Mia aitisi syndesis tha emfanistei syntoma."
        "safe_urls_remove_intro" = "Afto to script tha afairesei tis kataxoriseis tou ATTACK Simulator pou prosthesan proigoumenes ekdoseis sti lista epitrepomenon URL tou Advanced Delivery (Simulation URLs). Oi alles kataxoriseis kai oi politikes Safe Links den tropopoiountai. Mia aitisi syndesis tha emfanistei syntoma."
        "safe_urls_check_intro" = "Afto to script tha emfanisei tis kataxoriseis tou ATTACK Simulator pou prosthesan proigoumenes ekdoseis sti lista epitrepomenon URL tou Advanced Delivery (Simulation URLs). Mia aitisi syndesis tha emfanistei syntoma."
        "allowed_senders_add_intro" = "Afto to script tha prosthesei ta domains apostolea tou ATTACK Simulator stin proepilegmeni politiki filtrou spam kai tha afairesei ta domains selidon proorismou pou prosthesan proigoumenes ekdoseis. Mia aitisi syndesis tha emfanistei syntoma."
        "allowed_senders_remove_intro" = "Afto to script tha afairesei ta domains tou ATTACK Simulator apo tin proepilegmeni politiki filtrou spam. Mia aitisi syndesis tha emfanistei syntoma."
        "allowed_senders_check_intro" = "Afto to script tha elegxei ta domains tou ATTACK Simulator stin proepilegmeni politiki filtrou spam. Mia aitisi syndesis tha emfanistei syntoma."
        "defender_add_intro" = "Afto to script tha prosthesei tis rythmiseis tou ATTACK Simulator sto Microsoft 365 Defender. Mia aitisi syndesis tha emfanistei syntoma."
        "defender_remove_intro" = "Afto to script tha afairesei tis rythmiseis tou ATTACK Simulator apo to Microsoft 365 Defender. Mia aitisi syndesis tha emfanistei syntoma."
        "defender_check_intro" = "Afto to script tha elegxei tis rythmiseis tou ATTACK Simulator sto Microsoft 365 Defender. Mia aitisi syndesis tha emfanistei syntoma."
        "transport_rule_add_intro" = "Afto to script tha prosthesei ton kanona metaforas tou ATTACK Simulator. Mia aitisi syndesis tha emfanistei syntoma."
        "transport_rule_remove_intro" = "Afto to script tha afairesei ton kanona metaforas tou ATTACK Simulator. Mia aitisi syndesis tha emfanistei syntoma."
        "transport_rule_check_intro" = "Afto to script tha elegxei ton kanona metaforas tou ATTACK Simulator. Mia aitisi syndesis tha emfanistei syntoma."
        "safe_senders_add_intro" = "Afto to script tha prosthesei ta domains apostolea tou ATTACK Simulator sti lista asfalon apostoleon gia ola ta grammatokivotia kai tha afairesei ta domains selidon proorismou pou prosthesan proigoumenes ekdoseis. Mia aitisi syndesis tha emfanistei syntoma."
        "safe_senders_remove_intro" = "Afto to script tha afairesei ta domains tou ATTACK Simulator apo ti lista asfalon apostoleon gia ola ta grammatokivotia. Mia aitisi syndesis tha emfanistei syntoma."
        "safe_senders_check_intro" = "Afto to script tha elegxei an ta domains tou ATTACK Simulator einai sti lista asfalon apostoleon. Mia aitisi syndesis tha emfanistei syntoma."

        # Registry v4 (2026-11-27): Simulation URLs cleanup, transport rule IPs
        "safe_urls_not_needed" = "Ta Simulation URLs to allow den chreiazontai gia tis prosomoioseis email: i Microsoft epitrepei aftomata tous syndesmous tous. Den prostethike tipota."
        "safe_urls_none_found" = "Den yparchoun kataxoriseis tou ATTACK Simulator sti lista Simulation URLs. Den yparchei tipota gia afairesi."
        "safe_urls_leftovers" = "Proigoumenes ekdoseis afton ton scripts prosthesan afta ta Simulation URLs. Den chreiazontai. Afaireste ta me to _safe-urls-remove.ps1:"
        "safe_urls_cleanup_label" = " - Simulation URLs: Afairesi ton kataxoriseon tou ATTACK Simulator pou prosthesan proigoumenes ekdoseis (den chreiazontai gia tis prosomoioseis email)"
        "sender_cleanup_label" = " - Epitrepomenoi kai Asfaleis Apostoleis: afairesi ton domains selidon proorismou pou prosthesan proigoumenes ekdoseis ({0}): {1}"
        "transport_rule_updated" = "O kanonas metaforas '{0}' periechei pleon tis trechouses IP apostolis mas."
        "transport_rule_ips_ok" = "O kanonas metaforas '{0}' periechei oles tis trechouses IP apostolis mas."
        "transport_rule_missing_ips" = "Ston kanona metaforas '{0}' leipoun oi akolouthes IP apostolis (ekteleste to _transport-rule-add.ps1):"
        "transport_rule_extra_ips" = "O kanonas metaforas '{0}' periechei IP apo tis opoies den stelnoume pleon (ekteleste to _transport-rule-add.ps1 gia na ton enimerosete):"
        "invalid_ip" = "Mi egkyri diefthynsi IP i evros: {0}"

        # Language selection
        "select_language" = "Select language / Seleccione idioma / Selectati limba / Epilogi glossa / Choisissez la langue / Sprache waehlen:"
        "language_options" = "1. English  2. Spanish  3. Romanian  4. Greek  5. French  6. German"
        "invalid_selection" = "Mi egkyri epilogi. Chrisimopoieitai Agglika."
    }
    "fr" = @{
        # Prompt
        "continue_prompt" = "[?] Voulez-vous continuer? (Y/n)"
        "script_stopped" = "Execution du script arretee."

        # Connect
        "module_not_installed" = "Le module ExchangeOnlineManagement n'est pas installe."
        "install_module_prompt" = "Voulez-vous l'installer maintenant? (Y/n)"
        "module_required" = "Le module ExchangeOnlineManagement est requis. Veuillez l'installer manuellement."

        # Download
        "data_downloaded" = "Donnees telechargees avec succes."
        "download_failed" = "Echec du telechargement des donnees depuis {0}. Erreur: {1}"
        "download_empty" = "La liste telechargee est vide."
        "downloading_domains" = "Telechargement de la liste des domaines depuis ATTACK Simulator..."
        "downloading_ips" = "Telechargement de la liste des adresses IP depuis ATTACK Simulator..."
        "downloading_landing_domains" = "Telechargement de la liste des domaines de pages de destination depuis ATTACK Simulator..."

        # Data/Custom
        "custom_email_domains_prompt" = "[?] Souhaitez-vous ajouter des domaines email personnalises? (y/N)"
        "custom_landing_domains_prompt" = "[?] Souhaitez-vous ajouter des domaines de pages de destination personnalises? (y/N)"
        "enter_custom_email_domains" = "Veuillez saisir vos domaines email personnalises."
        "enter_custom_landing_domains" = "Veuillez saisir vos domaines de pages de destination personnalises."
        "enter_domains_comma_separated" = "Veuillez entrer les domaines personnalises separes par des virgules."
        "custom_domains_added" = "Domaines personnalises ajoutes avec succes."
        "invalid_domain_custom" = "Domaine invalide: {0}"
        "please_try_again" = "Veuillez reessayer."

        # Safe URLs
        "removing_url" = "Suppression de {0} de la liste des URLs securisees."

        # Defender
        "updated_connection_filter" = "La politique de filtre de connexion par defaut a ete mise a jour avec les nouvelles IP autorisees."
        "no_connection_filter" = "Aucune politique de filtre de connexion par defaut trouvee."
        "removed_ips_connection_filter" = "Les IP d'ATTACK Simulator ont ete supprimees de la politique de filtre de connexion par defaut."
        "missing_ips" = "Les adresses IP suivantes sont manquantes dans la politique de filtre de connexion:"
        "all_ips_added" = "Toutes les adresses IP sont ajoutees a la politique de filtre de connexion."
        "existing_simulation_found" = "Simulation existante trouvee. Mise a jour..."
        "no_changes_detected" = "Aucun changement detecte. Passage..."
        "added_ips_domains" = "Ajout de {0} nouvelles IP et {1} nouveaux domaines a la configuration de simulation de phishing tierce."
        "removed_ips_domains" = "Suppression de {0} IP et {1} domaines de la configuration de simulation de phishing tierce."
        "updated_phishing_simulation" = "Configuration de simulation de phishing tierce mise a jour avec succes."
        "no_simulation_found" = "Aucune simulation existante trouvee. Creation d'une nouvelle configuration..."
        "added_phishing_simulation" = "Nouvelle configuration de simulation de phishing tierce ajoutee avec succes."
        "created_phishing_simulation_policy" = "Strategie de simulation de phishing tierce (PhishSimOverridePolicy) creee."
        "removed_phishing_simulation" = "Configuration de simulation de phishing tierce supprimee avec succes."
        "no_existing_simulation" = "Aucune simulation existante trouvee."
        "checking_updates" = "Simulation existante trouvee. Verification des mises a jour..."
        "missing_domains_simulation" = "Domaines manquants trouves dans la configuration de simulation:"
        "all_domains_up_to_date" = "Tous les domaines email sont a jour."
        "missing_ips_simulation" = "IP manquantes trouvees dans la configuration de simulation:"
        "all_ips_up_to_date" = "Toutes les IP sont a jour."
        "adding_defender_settings" = "Ajout des parametres ATTACK Simulator dans Microsoft 365 Defender..."
        "removing_defender_settings" = "Suppression des parametres ATTACK Simulator de Microsoft 365 Defender..."
        "checking_defender_settings" = "Verification des parametres ATTACK Simulator dans Microsoft 365 Defender..."

        # Defender for Endpoint (TiIndicators)
        "graph_module_not_installed" = "Le module Microsoft.Graph.Security n'est pas installe."
        "install_graph_module_prompt" = "Voulez-vous l'installer maintenant? (Y/n)"
        "graph_module_required" = "Le module Microsoft.Graph.Security est requis. Veuillez l'installer manuellement."
        "connecting_defender_endpoint" = "Connexion a Microsoft Defender pour point de terminaison..."
        "connected_defender_endpoint" = "Connecte a Microsoft Defender pour point de terminaison."
        "adding_defender_endpoint_indicators" = "Ajout des indicateurs ATTACK Simulator dans Microsoft Defender pour point de terminaison..."
        "removing_defender_endpoint_indicators" = "Suppression des indicateurs ATTACK Simulator de Microsoft Defender pour point de terminaison..."
        "checking_defender_endpoint_indicators" = "Verification des indicateurs ATTACK Simulator dans Microsoft Defender pour point de terminaison..."
        "indicator_added_domain" = "Indicateur d'autorisation ajoute pour le domaine: {0}"
        "indicator_added_ip" = "Indicateur d'autorisation ajoute pour l'IP: {0}"
        "indicator_exists_domain" = "L'indicateur d'autorisation existe deja pour le domaine: {0}"
        "indicator_exists_ip" = "L'indicateur d'autorisation existe deja pour l'IP: {0}"
        "indicator_removed_domain" = "Indicateur d'autorisation supprime pour le domaine: {0}"
        "indicator_removed_ip" = "Indicateur d'autorisation supprime pour l'IP: {0}"
        "missing_indicators_domains" = "Les indicateurs de domaine suivants sont manquants dans Defender pour point de terminaison:"
        "missing_indicators_ips" = "Les indicateurs IP suivants sont manquants dans Defender pour point de terminaison:"
        "all_domain_indicators_present" = "Tous les indicateurs de domaine sont presents dans Defender pour point de terminaison."
        "all_ip_indicators_present" = "Tous les indicateurs IP sont presents dans Defender pour point de terminaison."
        "failed_add_indicator" = "Echec de l'ajout de l'indicateur pour {0}: {1}"
        "failed_remove_indicator" = "Echec de la suppression de l'indicateur pour {0}: {1}"
        "no_indicators_found" = "Aucun indicateur ATTACK Simulator trouve dans Defender pour point de terminaison."
        "defender_endpoint_add_intro" = "Ce script ajoutera les domaines et IPs d'ATTACK Simulator comme indicateurs d'autorisation dans Microsoft Defender pour point de terminaison. Cela empeche les blocages SmartScreen pour les URLs de simulation. Une invite de connexion apparaitra sous peu."
        "defender_endpoint_remove_intro" = "Ce script supprimera les indicateurs d'autorisation ATTACK Simulator de Microsoft Defender pour point de terminaison. Une invite de connexion apparaitra sous peu."
        "defender_endpoint_check_intro" = "Ce script verifiera les indicateurs d'autorisation ATTACK Simulator dans Microsoft Defender pour point de terminaison. Une invite de connexion apparaitra sous peu."
        "defender_endpoint_label" = " - Defender pour point de terminaison: Ajouter des indicateurs d'autorisation pour {0} domaines et {1} IPs pour eviter les blocages SmartScreen"

        # Allowed Senders
        "invalid_domain" = "Format de domaine invalide: {0}"
        "updated_antispam_policy" = "La politique antispam entrante par defaut a ete mise a jour avec les nouveaux domaines autorises."
        "no_antispam_policy" = "Aucune politique antispam entrante par defaut trouvee."
        "removing_domains" = "Suppression des domaines: {0}"
        "unexpected_data_type" = "Type de donnees inattendu dans AllowedSenderDomains"
        "missing_domains_antispam" = "Les domaines email suivants sont manquants dans la politique antispam entrante:"
        "all_domains_added" = "Tous les domaines requis sont ajoutes a la politique antispam entrante."

        # Transport Rule
        "creating_transport_rule" = "Creation de la regle de transport '{0}'..."
        "transport_rule_created" = "La regle de transport '{0}' a ete creee."
        "transport_rule_exists" = "La regle de transport '{0}' existe deja avec nos IP d'envoi actuelles."
        "failed_create_transport_rule" = "Echec de la creation de la regle de transport '{0}': {1}"
        "transport_rule_not_exist" = "La regle de transport '{0}' n'existe pas."
        "transport_rule_exists_check" = "La regle de transport '{0}' existe."
        "removing_transport_rule" = "Suppression de la regle de transport '{0}'..."
        "transport_rule_removed" = "La regle de transport '{0}' a ete supprimee."
        "failed_remove_transport_rule" = "Echec de la suppression de la regle de transport '{0}': {1}"

        # Safe Senders
        "domains_added_safe_senders" = "Les domaines suivants ont ete ajoutes a la liste des expediteurs surs pour {0}: {1}"
        "failed_update_safe_senders" = "Echec de la mise a jour des expediteurs surs pour {0}: {1}"
        "failed_retrieve_mailboxes" = "Echec de la recuperation des boites aux lettres: {0}"
        "enter_email_check" = "Saisissez une adresse email pour verifier si elle a la bonne configuration d'expediteurs surs."
        "email_prompt" = "Adresse email (ou appuyez sur entree pour en utiliser une aleatoire de votre compte)"
        "using_email" = "Utilisation de l'adresse email: {0}"
        "invalid_email" = "Adresse email invalide: {0}"
        "safe_sender_config_for" = "La configuration des expediteurs surs pour {0} est:"
        "safe_sender_config_complete" = "Configuration des expediteurs surs pour {0}."
        "domains_removed_safe_senders" = "Les domaines suivants ont ete supprimes de la liste des expediteurs surs pour {0}: {1}"

        # Review
        "script_will_add" = "Le script ajoutera les parametres suivants:"
        "allowed_senders_label" = " - Expediteurs Autorises ({0}): {1}"
        "transport_rule_label" = " - Regle de Transport: Contourner le filtrage antispam pour les emails provenant de nos IP d'envoi ({0}): {1}"
        "safe_senders_label" = " - Expediteurs Surs ({0}): {1}"
        "defender_ips_label" = " - Defender: Ajouter les IP suivantes a la liste des IP autorisees ({0}): {1}"
        "defender_email_domains_label" = " - Defender: Domaines Advanced Delivery, nos domaines expediteurs et ats.<domain> ({0}): {1}"
        "review_confirm" = "Veuillez verifier les parametres et confirmer"

        # Whitelist
        "whitelist_intro" = "Ce script ajoutera ATTACK Simulator a la liste blanche d'Office 365. Il combine les operations sur la regle de transport, les expediteurs surs, les expediteurs autorises et Microsoft 365 Defender (Advanced Delivery), et supprime les Simulation URLs ajoutees par les versions precedentes. Les politiques Safe Links ne sont pas modifiees. Une seule invite de connexion Exchange Online apparaitra."
        "done_wait" = "Termine. Veuillez patienter 10 minutes pour que les parametres soient propages."
        "step_allowed_senders" = "Expediteurs Autorises"
        "step_transport_rule" = "Regle de Transport"
        "step_safe_senders" = "Expediteurs Surs"
        "step_safe_urls" = "Simulation URLs"
        "step_defender" = "Microsoft 365 Defender"
        "step_failed" = "L'etape {0} n'a pas abouti: {1}"
        "steps_failed" = "Etapes qui n'ont pas abouti: {0}"
        "run_again" = "Executez a nouveau le script pour les terminer. Il peut etre relance sans risque: les parametres deja en place restent inchanges."
        "defender_retired_ips_label" = " - Defender: Supprimer nos anciennes IP d'envoi de la liste des IP autorisees et d'Advanced Delivery ({0}): {1} (toutes les autres entrees sont conservees)"
        "retired_ips_present" = "Les IP suivantes, depuis lesquelles nous n'envoyons plus, sont encore autorisees (executez _defender-add.ps1 pour les supprimer):"
        "other_entries_kept" = "Toutes les autres entrees ont ete conservees, la configuration elle-meme n'a donc pas ete supprimee."

        # Individual scripts
        "safe_urls_add_intro" = "Les Simulation URLs to allow ne sont pas necessaires pour les simulations par email, ce script n'en ajoute donc plus aucune. Il affiche seulement les entrees ATTACK Simulator ajoutees par les versions precedentes. Une invite de connexion apparaitra sous peu."
        "safe_urls_remove_intro" = "Ce script supprimera les entrees ATTACK Simulator ajoutees par les versions precedentes a la liste des URLs autorisees d'Advanced Delivery (Simulation URLs). Les autres entrees et les politiques Safe Links ne sont pas modifiees. Une invite de connexion apparaitra sous peu."
        "safe_urls_check_intro" = "Ce script affichera les entrees ATTACK Simulator ajoutees par les versions precedentes a la liste des URLs autorisees d'Advanced Delivery (Simulation URLs). Une invite de connexion apparaitra sous peu."
        "allowed_senders_add_intro" = "Ce script ajoutera les domaines expediteurs ATTACK Simulator a la politique de filtre antispam par defaut et supprimera les domaines de pages de destination ajoutes par les versions precedentes. Une invite de connexion apparaitra sous peu."
        "allowed_senders_remove_intro" = "Ce script supprimera les domaines ATTACK Simulator de la politique de filtre antispam par defaut. Une invite de connexion apparaitra sous peu."
        "allowed_senders_check_intro" = "Ce script verifiera les domaines ATTACK Simulator dans la politique de filtre antispam par defaut. Une invite de connexion apparaitra sous peu."
        "defender_add_intro" = "Ce script ajoutera les parametres ATTACK Simulator a Microsoft 365 Defender. Une invite de connexion apparaitra sous peu."
        "defender_remove_intro" = "Ce script supprimera les parametres ATTACK Simulator de Microsoft 365 Defender. Une invite de connexion apparaitra sous peu."
        "defender_check_intro" = "Ce script verifiera les parametres ATTACK Simulator dans Microsoft 365 Defender. Une invite de connexion apparaitra sous peu."
        "transport_rule_add_intro" = "Ce script ajoutera la regle de transport ATTACK Simulator. Une invite de connexion apparaitra sous peu."
        "transport_rule_remove_intro" = "Ce script supprimera la regle de transport ATTACK Simulator. Une invite de connexion apparaitra sous peu."
        "transport_rule_check_intro" = "Ce script verifiera la regle de transport ATTACK Simulator. Une invite de connexion apparaitra sous peu."
        "safe_senders_add_intro" = "Ce script ajoutera les domaines expediteurs ATTACK Simulator a la liste des expediteurs surs de toutes les boites aux lettres et supprimera les domaines de pages de destination ajoutes par les versions precedentes. Une invite de connexion apparaitra sous peu."
        "safe_senders_remove_intro" = "Ce script supprimera les domaines ATTACK Simulator de la liste des expediteurs surs pour toutes les boites aux lettres. Une invite de connexion apparaitra sous peu."
        "safe_senders_check_intro" = "Ce script verifiera si les domaines ATTACK Simulator sont dans la liste des expediteurs surs. Une invite de connexion apparaitra sous peu."

        # Registry v4 (2026-11-27): Simulation URLs cleanup, transport rule IPs
        "safe_urls_not_needed" = "Les Simulation URLs to allow ne sont pas necessaires pour les simulations par email: Microsoft autorise automatiquement leurs liens. Rien n'a ete ajoute."
        "safe_urls_none_found" = "Aucune entree ATTACK Simulator dans la liste Simulation URLs. Rien a supprimer."
        "safe_urls_leftovers" = "Les versions precedentes de ces scripts ont ajoute ces Simulation URLs. Elles ne sont pas necessaires; supprimez-les avec _safe-urls-remove.ps1:"
        "safe_urls_cleanup_label" = " - Simulation URLs: Supprimer les entrees ATTACK Simulator ajoutees par les versions precedentes (inutiles pour les simulations par email)"
        "sender_cleanup_label" = " - Expediteurs Autorises et Expediteurs Surs: supprimer les domaines de pages de destination ajoutes par les versions precedentes ({0}): {1}"
        "transport_rule_updated" = "La regle de transport '{0}' contient desormais nos IP d'envoi actuelles."
        "transport_rule_ips_ok" = "La regle de transport '{0}' contient toutes nos IP d'envoi actuelles."
        "transport_rule_missing_ips" = "Il manque ces IP d'envoi dans la regle de transport '{0}' (executez _transport-rule-add.ps1):"
        "transport_rule_extra_ips" = "La regle de transport '{0}' contient des IP depuis lesquelles nous n'envoyons plus (executez _transport-rule-add.ps1 pour la mettre a jour):"
        "invalid_ip" = "Adresse IP ou plage invalide: {0}"

        # Language selection
        "select_language" = "Select language / Seleccione idioma / Selectati limba / Epilogi glossa / Choisissez la langue / Sprache waehlen:"
        "language_options" = "1. English  2. Spanish  3. Romanian  4. Greek  5. French  6. German"
        "invalid_selection" = "Selection invalide. Utilisation de l'anglais."
    }
    "de" = @{
        # Prompt
        "continue_prompt" = "[?] Moechten Sie fortfahren? (Y/n)"
        "script_stopped" = "Skriptausfuehrung gestoppt."

        # Connect
        "module_not_installed" = "Das Modul ExchangeOnlineManagement ist nicht installiert."
        "install_module_prompt" = "Moechten Sie es jetzt installieren? (Y/n)"
        "module_required" = "Das Modul ExchangeOnlineManagement ist erforderlich. Bitte installieren Sie es manuell."

        # Download
        "data_downloaded" = "Daten erfolgreich heruntergeladen."
        "download_failed" = "Fehler beim Herunterladen der Daten von {0}. Fehler: {1}"
        "download_empty" = "Die heruntergeladene Liste ist leer."
        "downloading_domains" = "Liste der Domains von ATTACK Simulator wird heruntergeladen..."
        "downloading_ips" = "Liste der IP-Adressen von ATTACK Simulator wird heruntergeladen..."
        "downloading_landing_domains" = "Liste der Landingpage-Domains von ATTACK Simulator wird heruntergeladen..."

        # Data/Custom
        "custom_email_domains_prompt" = "[?] Moechten Sie benutzerdefinierte E-Mail-Domains hinzufuegen? (y/N)"
        "custom_landing_domains_prompt" = "[?] Moechten Sie benutzerdefinierte Landingpage-Domains hinzufuegen? (y/N)"
        "enter_custom_email_domains" = "Bitte geben Sie Ihre benutzerdefinierten E-Mail-Domains ein."
        "enter_custom_landing_domains" = "Bitte geben Sie Ihre benutzerdefinierten Landingpage-Domains ein."
        "enter_domains_comma_separated" = "Bitte geben Sie die benutzerdefinierten Domains durch Kommas getrennt ein."
        "custom_domains_added" = "Benutzerdefinierte Domains erfolgreich hinzugefuegt."
        "invalid_domain_custom" = "Ungueltige Domain: {0}"
        "please_try_again" = "Bitte versuchen Sie es erneut."

        # Safe URLs
        "removing_url" = "{0} wird aus der Liste sicherer URLs entfernt."

        # Defender
        "updated_connection_filter" = "Die Standard-Verbindungsfilterrichtlinie wurde mit den neuen erlaubten IPs aktualisiert."
        "no_connection_filter" = "Keine Standard-Verbindungsfilterrichtlinie gefunden."
        "removed_ips_connection_filter" = "Die ATTACK Simulator IPs wurden aus der Standard-Verbindungsfilterrichtlinie entfernt."
        "missing_ips" = "Die folgenden IP-Adressen fehlen in der Verbindungsfilterrichtlinie:"
        "all_ips_added" = "Alle IP-Adressen sind zur Verbindungsfilterrichtlinie hinzugefuegt."
        "existing_simulation_found" = "Bestehende Simulation gefunden. Aktualisierung..."
        "no_changes_detected" = "Keine Aenderungen erkannt. Ueberspringe..."
        "added_ips_domains" = "{0} neue IPs und {1} neue Domains zur Drittanbieter-Phishing-Simulationskonfiguration hinzugefuegt."
        "removed_ips_domains" = "{0} IPs und {1} Domains aus der Drittanbieter-Phishing-Simulationskonfiguration entfernt."
        "updated_phishing_simulation" = "Drittanbieter-Phishing-Simulationskonfiguration erfolgreich aktualisiert."
        "no_simulation_found" = "Keine bestehende Simulation gefunden. Neue Konfiguration wird erstellt..."
        "added_phishing_simulation" = "Neue Drittanbieter-Phishing-Simulationskonfiguration erfolgreich hinzugefuegt."
        "created_phishing_simulation_policy" = "Drittanbieter-Phishing-Simulationsrichtlinie (PhishSimOverridePolicy) erstellt."
        "removed_phishing_simulation" = "Drittanbieter-Phishing-Simulationskonfiguration erfolgreich entfernt."
        "no_existing_simulation" = "Keine bestehende Simulation gefunden."
        "checking_updates" = "Bestehende Simulation gefunden. Pruefe auf Updates..."
        "missing_domains_simulation" = "Fehlende Domains in der Simulationskonfiguration gefunden:"
        "all_domains_up_to_date" = "Alle E-Mail-Domains sind aktuell."
        "missing_ips_simulation" = "Fehlende IPs in der Simulationskonfiguration gefunden:"
        "all_ips_up_to_date" = "Alle IPs sind aktuell."
        "adding_defender_settings" = "ATTACK Simulator Einstellungen werden zu Microsoft 365 Defender hinzugefuegt..."
        "removing_defender_settings" = "ATTACK Simulator Einstellungen werden aus Microsoft 365 Defender entfernt..."
        "checking_defender_settings" = "ATTACK Simulator Einstellungen werden in Microsoft 365 Defender ueberprueft..."

        # Defender for Endpoint (TiIndicators)
        "graph_module_not_installed" = "Das Modul Microsoft.Graph.Security ist nicht installiert."
        "install_graph_module_prompt" = "Moechten Sie es jetzt installieren? (Y/n)"
        "graph_module_required" = "Das Modul Microsoft.Graph.Security ist erforderlich. Bitte installieren Sie es manuell."
        "connecting_defender_endpoint" = "Verbindung zu Microsoft Defender fuer Endpunkt wird hergestellt..."
        "connected_defender_endpoint" = "Verbunden mit Microsoft Defender fuer Endpunkt."
        "adding_defender_endpoint_indicators" = "ATTACK Simulator Indikatoren werden zu Microsoft Defender fuer Endpunkt hinzugefuegt..."
        "removing_defender_endpoint_indicators" = "ATTACK Simulator Indikatoren werden aus Microsoft Defender fuer Endpunkt entfernt..."
        "checking_defender_endpoint_indicators" = "ATTACK Simulator Indikatoren werden in Microsoft Defender fuer Endpunkt ueberprueft..."
        "indicator_added_domain" = "Erlaubnisindikator fuer Domain hinzugefuegt: {0}"
        "indicator_added_ip" = "Erlaubnisindikator fuer IP hinzugefuegt: {0}"
        "indicator_exists_domain" = "Erlaubnisindikator existiert bereits fuer Domain: {0}"
        "indicator_exists_ip" = "Erlaubnisindikator existiert bereits fuer IP: {0}"
        "indicator_removed_domain" = "Erlaubnisindikator fuer Domain entfernt: {0}"
        "indicator_removed_ip" = "Erlaubnisindikator fuer IP entfernt: {0}"
        "missing_indicators_domains" = "Die folgenden Domain-Indikatoren fehlen in Defender fuer Endpunkt:"
        "missing_indicators_ips" = "Die folgenden IP-Indikatoren fehlen in Defender fuer Endpunkt:"
        "all_domain_indicators_present" = "Alle Domain-Indikatoren sind in Defender fuer Endpunkt vorhanden."
        "all_ip_indicators_present" = "Alle IP-Indikatoren sind in Defender fuer Endpunkt vorhanden."
        "failed_add_indicator" = "Fehler beim Hinzufuegen des Indikators fuer {0}: {1}"
        "failed_remove_indicator" = "Fehler beim Entfernen des Indikators fuer {0}: {1}"
        "no_indicators_found" = "Keine ATTACK Simulator Indikatoren in Defender fuer Endpunkt gefunden."
        "defender_endpoint_add_intro" = "Dieses Skript wird die ATTACK Simulator Domains und IPs als Erlaubnisindikatoren in Microsoft Defender fuer Endpunkt hinzufuegen. Dies verhindert SmartScreen-Blockierungen fuer Simulations-URLs. Eine Anmeldeaufforderung erscheint in Kuerze."
        "defender_endpoint_remove_intro" = "Dieses Skript wird die ATTACK Simulator Erlaubnisindikatoren aus Microsoft Defender fuer Endpunkt entfernen. Eine Anmeldeaufforderung erscheint in Kuerze."
        "defender_endpoint_check_intro" = "Dieses Skript wird die ATTACK Simulator Erlaubnisindikatoren in Microsoft Defender fuer Endpunkt ueberpruefen. Eine Anmeldeaufforderung erscheint in Kuerze."
        "defender_endpoint_label" = " - Defender fuer Endpunkt: Erlaubnisindikatoren fuer {0} Domains und {1} IPs hinzufuegen, um SmartScreen-Blockierungen zu verhindern"

        # Allowed Senders
        "invalid_domain" = "Ungueltiges Domainformat: {0}"
        "updated_antispam_policy" = "Die Standard-Antispam-Eingangsrichtlinie wurde mit den neuen erlaubten Domains aktualisiert."
        "no_antispam_policy" = "Keine Standard-Antispam-Eingangsrichtlinie gefunden."
        "removing_domains" = "Domains werden entfernt: {0}"
        "unexpected_data_type" = "Unerwarteter Datentyp in AllowedSenderDomains"
        "missing_domains_antispam" = "Die folgenden E-Mail-Domains fehlen in der Antispam-Eingangsrichtlinie:"
        "all_domains_added" = "Alle erforderlichen Domains sind zur Antispam-Eingangsrichtlinie hinzugefuegt."

        # Transport Rule
        "creating_transport_rule" = "Transportregel '{0}' wird erstellt..."
        "transport_rule_created" = "Die Transportregel '{0}' wurde erstellt."
        "transport_rule_exists" = "Die Transportregel '{0}' existiert bereits mit unseren aktuellen Sende-IPs."
        "failed_create_transport_rule" = "Fehler beim Erstellen der Transportregel '{0}': {1}"
        "transport_rule_not_exist" = "Die Transportregel '{0}' existiert nicht."
        "transport_rule_exists_check" = "Die Transportregel '{0}' existiert."
        "removing_transport_rule" = "Transportregel '{0}' wird entfernt..."
        "transport_rule_removed" = "Die Transportregel '{0}' wurde entfernt."
        "failed_remove_transport_rule" = "Fehler beim Entfernen der Transportregel '{0}': {1}"

        # Safe Senders
        "domains_added_safe_senders" = "Die folgenden Domains wurden zur Liste sicherer Absender fuer {0} hinzugefuegt: {1}"
        "failed_update_safe_senders" = "Fehler beim Aktualisieren sicherer Absender fuer {0}: {1}"
        "failed_retrieve_mailboxes" = "Fehler beim Abrufen der Postfaecher: {0}"
        "enter_email_check" = "Geben Sie eine E-Mail-Adresse ein, um zu pruefen, ob sie die richtige Konfiguration sicherer Absender hat."
        "email_prompt" = "E-Mail-Adresse (oder druecken Sie Enter, um eine zufaellige aus Ihrem Konto zu verwenden)"
        "using_email" = "Verwende E-Mail-Adresse: {0}"
        "invalid_email" = "Ungueltige E-Mail-Adresse: {0}"
        "safe_sender_config_for" = "Die Konfiguration sicherer Absender fuer {0} ist:"
        "safe_sender_config_complete" = "Konfiguration sicherer Absender fuer {0}."
        "domains_removed_safe_senders" = "Die folgenden Domains wurden aus der Liste sicherer Absender fuer {0} entfernt: {1}"

        # Review
        "script_will_add" = "Das Skript wird die folgenden Einstellungen hinzufuegen:"
        "allowed_senders_label" = " - Erlaubte Absender ({0}): {1}"
        "transport_rule_label" = " - Transportregel: Spamfilterung fuer E-Mails von unseren Sende-IPs ueberspringen ({0}): {1}"
        "safe_senders_label" = " - Sichere Absender ({0}): {1}"
        "defender_ips_label" = " - Defender: Folgende IPs zur IP-Erlaubnisliste hinzufuegen ({0}): {1}"
        "defender_email_domains_label" = " - Defender: Advanced-Delivery-Domains, unsere Absenderdomains und ats.<domain> ({0}): {1}"
        "review_confirm" = "Bitte ueberpruefen Sie die Einstellungen und bestaetigen Sie"

        # Whitelist
        "whitelist_intro" = "Dieses Skript wird ATTACK Simulator zur Office 365 Whitelist hinzufuegen. Es kombiniert die Schritte Transportregel, sichere Absender, erlaubte Absender und Microsoft 365 Defender (Advanced Delivery) und entfernt die Simulation URLs, die fruehere Versionen hinzugefuegt haben. Safe-Links-Richtlinien werden nicht geaendert. Es erscheint eine einzige Exchange-Online-Anmeldeaufforderung."
        "done_wait" = "Fertig. Bitte warten Sie 10 Minuten, bis die Einstellungen uebernommen wurden."
        "step_allowed_senders" = "Erlaubte Absender"
        "step_transport_rule" = "Transportregel"
        "step_safe_senders" = "Sichere Absender"
        "step_safe_urls" = "Simulation URLs"
        "step_defender" = "Microsoft 365 Defender"
        "step_failed" = "Der Schritt '{0}' konnte nicht abgeschlossen werden: {1}"
        "steps_failed" = "Nicht abgeschlossene Schritte: {0}"
        "run_again" = "Fuehren Sie das Skript erneut aus, um sie abzuschliessen. Es kann gefahrlos wiederholt werden: bereits vorhandene Einstellungen bleiben unveraendert."
        "defender_retired_ips_label" = " - Defender: Unsere frueheren Sende-IPs aus der IP-Erlaubnisliste und aus Advanced Delivery entfernen ({0}): {1} (alle anderen Eintraege bleiben erhalten)"
        "retired_ips_present" = "Folgende IPs, von denen wir nicht mehr senden, sind noch erlaubt (fuehren Sie _defender-add.ps1 aus, um sie zu entfernen):"
        "other_entries_kept" = "Alle anderen Eintraege wurden beibehalten, daher wurde die Konfiguration selbst nicht entfernt."

        # Individual scripts
        "safe_urls_add_intro" = "Simulation URLs to allow werden fuer E-Mail-Simulationen nicht benoetigt, daher fuegt dieses Skript keine mehr hinzu. Es listet nur die ATTACK Simulator Eintraege auf, die fruehere Versionen hinzugefuegt haben. Eine Anmeldeaufforderung erscheint in Kuerze."
        "safe_urls_remove_intro" = "Dieses Skript wird die ATTACK Simulator Eintraege entfernen, die fruehere Versionen zur URL-Erlaubnisliste von Advanced Delivery (Simulation URLs) hinzugefuegt haben. Andere Eintraege und Safe-Links-Richtlinien werden nicht geaendert. Eine Anmeldeaufforderung erscheint in Kuerze."
        "safe_urls_check_intro" = "Dieses Skript wird die ATTACK Simulator Eintraege auflisten, die fruehere Versionen zur URL-Erlaubnisliste von Advanced Delivery (Simulation URLs) hinzugefuegt haben. Eine Anmeldeaufforderung erscheint in Kuerze."
        "allowed_senders_add_intro" = "Dieses Skript wird die ATTACK Simulator Absenderdomains zur Standard-Antispam-Filterrichtlinie hinzufuegen und die Landingpage-Domains entfernen, die fruehere Versionen hinzugefuegt haben. Eine Anmeldeaufforderung erscheint in Kuerze."
        "allowed_senders_remove_intro" = "Dieses Skript wird die ATTACK Simulator Domains aus der Standard-Antispam-Filterrichtlinie entfernen. Eine Anmeldeaufforderung erscheint in Kuerze."
        "allowed_senders_check_intro" = "Dieses Skript wird die ATTACK Simulator Domains in der Standard-Antispam-Filterrichtlinie ueberpruefen. Eine Anmeldeaufforderung erscheint in Kuerze."
        "defender_add_intro" = "Dieses Skript wird die ATTACK Simulator Einstellungen zu Microsoft 365 Defender hinzufuegen. Eine Anmeldeaufforderung erscheint in Kuerze."
        "defender_remove_intro" = "Dieses Skript wird die ATTACK Simulator Einstellungen aus Microsoft 365 Defender entfernen. Eine Anmeldeaufforderung erscheint in Kuerze."
        "defender_check_intro" = "Dieses Skript wird die ATTACK Simulator Einstellungen in Microsoft 365 Defender ueberpruefen. Eine Anmeldeaufforderung erscheint in Kuerze."
        "transport_rule_add_intro" = "Dieses Skript wird die ATTACK Simulator Transportregel hinzufuegen. Eine Anmeldeaufforderung erscheint in Kuerze."
        "transport_rule_remove_intro" = "Dieses Skript wird die ATTACK Simulator Transportregel entfernen. Eine Anmeldeaufforderung erscheint in Kuerze."
        "transport_rule_check_intro" = "Dieses Skript wird die ATTACK Simulator Transportregel ueberpruefen. Eine Anmeldeaufforderung erscheint in Kuerze."
        "safe_senders_add_intro" = "Dieses Skript wird die ATTACK Simulator Absenderdomains zur Liste sicherer Absender aller Postfaecher hinzufuegen und die Landingpage-Domains entfernen, die fruehere Versionen hinzugefuegt haben. Eine Anmeldeaufforderung erscheint in Kuerze."
        "safe_senders_remove_intro" = "Dieses Skript wird die ATTACK Simulator Domains aus der Liste sicherer Absender fuer alle Postfaecher entfernen. Eine Anmeldeaufforderung erscheint in Kuerze."
        "safe_senders_check_intro" = "Dieses Skript wird ueberpruefen, ob die ATTACK Simulator Domains in der Liste sicherer Absender sind. Eine Anmeldeaufforderung erscheint in Kuerze."

        # Registry v4 (2026-11-27): Simulation URLs cleanup, transport rule IPs
        "safe_urls_not_needed" = "Simulation URLs to allow werden fuer E-Mail-Simulationen nicht benoetigt: Microsoft laesst deren Links automatisch zu. Es wurde nichts hinzugefuegt."
        "safe_urls_none_found" = "Keine ATTACK Simulator Eintraege in der Liste Simulation URLs. Nichts zu entfernen."
        "safe_urls_leftovers" = "Fruehere Versionen dieser Skripte haben diese Simulation URLs hinzugefuegt. Sie werden nicht benoetigt; entfernen Sie sie mit _safe-urls-remove.ps1:"
        "safe_urls_cleanup_label" = " - Simulation URLs: Die ATTACK Simulator Eintraege entfernen, die fruehere Versionen hinzugefuegt haben (fuer E-Mail-Simulationen nicht benoetigt)"
        "sender_cleanup_label" = " - Erlaubte und Sichere Absender: die Landingpage-Domains entfernen, die fruehere Versionen hinzugefuegt haben ({0}): {1}"
        "transport_rule_updated" = "Die Transportregel '{0}' enthaelt jetzt unsere aktuellen Sende-IPs."
        "transport_rule_ips_ok" = "Die Transportregel '{0}' enthaelt alle unsere aktuellen Sende-IPs."
        "transport_rule_missing_ips" = "In der Transportregel '{0}' fehlen diese Sende-IPs (fuehren Sie _transport-rule-add.ps1 aus):"
        "transport_rule_extra_ips" = "Die Transportregel '{0}' enthaelt IPs, von denen wir nicht mehr senden (fuehren Sie _transport-rule-add.ps1 aus, um sie zu aktualisieren):"
        "invalid_ip" = "Ungueltige IP-Adresse oder ungueltiger Bereich: {0}"

        # Language selection
        "select_language" = "Select language / Seleccione idioma / Selectati limba / Epilogi glossa / Choisissez la langue / Sprache waehlen:"
        "language_options" = "1. English  2. Spanish  3. Romanian  4. Greek  5. French  6. German"
        "invalid_selection" = "Ungueltige Auswahl. Englisch wird verwendet."
    }
}

function Select-Language {
    $languages = @(
        @{ Code = "en"; Name = "English"; Hint = "Use arrow keys and press Enter" },
        @{ Code = "es"; Name = "Espanol"; Hint = "Use las flechas y presione Enter" },
        @{ Code = "ro"; Name = "Romana"; Hint = "Folositi sagetile si apasati Enter" },
        @{ Code = "el"; Name = "Ellinika"; Hint = "Xrisimopoiiste ta velakia kai patiste Enter" },
        @{ Code = "fr"; Name = "Francais"; Hint = "Utilisez les fleches et appuyez sur Entree" },
        @{ Code = "de"; Name = "Deutsch"; Hint = "Pfeiltasten und Enter druecken" }
    )

    $selectedIndex = 0
    $menuLines = $languages.Count + 3

    # ANSI escape sequences
    $esc = [char]27
    $moveUp = "$esc[{0}A"
    $clearLine = "$esc[2K"
    $green = "$esc[32m"
    $gray = "$esc[90m"
    $darkGray = "$esc[90m"
    $cyan = "$esc[36m"
    $reset = "$esc[0m"

    Write-Host "${cyan}$($script:Translations["en"]["select_language"])${reset}"
    Write-Host ""

    # Render menu function
    function Show-LanguageMenu {
        param($selected, $hint)

        # Move cursor up to redraw
        Write-Host -NoNewline ($moveUp -f $menuLines)

        for ($i = 0; $i -lt $languages.Count; $i++) {
            Write-Host -NoNewline $clearLine
            if ($i -eq $selected) {
                Write-Host "${green}  > $($languages[$i].Name)${reset}"
            } else {
                Write-Host "${gray}    $($languages[$i].Name)${reset}"
            }
        }
        Write-Host -NoNewline $clearLine
        Write-Host ""
        Write-Host -NoNewline $clearLine
        Write-Host "${darkGray}  $hint${reset}"
        Write-Host ""
    }

    # Reserve space for menu
    for ($i = 0; $i -lt $menuLines; $i++) {
        Write-Host ""
    }

    # Initial draw
    Show-LanguageMenu -selected $selectedIndex -hint $languages[$selectedIndex].Hint

    try {
        while ($true) {
            $key = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

            switch ($key.VirtualKeyCode) {
                38 { # UpArrow
                    if ($selectedIndex -gt 0) {
                        $selectedIndex--
                    } else {
                        $selectedIndex = $languages.Count - 1
                    }
                    Show-LanguageMenu -selected $selectedIndex -hint $languages[$selectedIndex].Hint
                }
                40 { # DownArrow
                    if ($selectedIndex -lt $languages.Count - 1) {
                        $selectedIndex++
                    } else {
                        $selectedIndex = 0
                    }
                    Show-LanguageMenu -selected $selectedIndex -hint $languages[$selectedIndex].Hint
                }
                13 { # Enter
                    $script:CurrentLanguage = $languages[$selectedIndex].Code
                    # Clear menu
                    Write-Host -NoNewline ($moveUp -f $menuLines)
                    for ($i = 0; $i -lt $menuLines; $i++) {
                        Write-Host -NoNewline $clearLine
                        Write-Host ""
                    }
                    Write-Host -NoNewline ($moveUp -f ($menuLines + 2))
                    for ($i = 0; $i -lt ($menuLines + 2); $i++) {
                        Write-Host -NoNewline $clearLine
                        Write-Host ""
                    }
                    Write-Host -NoNewline ($moveUp -f ($menuLines + 2))
                    return
                }
            }
        }
    } catch {
        $script:CurrentLanguage = "en"
    }
}

function Get-Translation {
    param(
        [Parameter(Mandatory=$true)]
        [string]$key,
        [Parameter(Mandatory=$false)]
        [object[]]$params
    )

    $text = $script:Translations[$script:CurrentLanguage][$key]
    if (-not $text) {
        $text = $script:Translations["en"][$key]
    }
    if (-not $text) {
        return $key
    }

    if ($params) {
        return $text -f $params
    }
    return $text
}

# Alias for convenience
function t {
    param(
        [Parameter(Mandatory=$true)]
        [string]$key,
        [Parameter(Mandatory=$false)]
        [object[]]$params
    )
    Get-Translation -key $key -params $params
}
