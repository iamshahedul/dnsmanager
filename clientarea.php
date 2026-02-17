<?php

use WHMCS\Database\Capsule;
use CloudflareDnsManager\ApiClient;
use CloudflareDnsManager\DnsParser;

if (!defined("WHMCS")) {
    die("This file cannot be accessed directly");
}

require_once __DIR__ . '/lib/ApiClient.php';
require_once __DIR__ . '/lib/DnsParser.php';

function dnsmanager_clientarea_logic($vars)
{
    // Restrict access to logged-in clients only
    if (!isset($_SESSION['uid']) || empty($_SESSION['uid'])) {
        header("Location: login.php");
        exit;
    }

    $action = isset($_REQUEST['action']) ? $_REQUEST['action'] : 'dashboard';
    $userid = (int) $_SESSION['uid'];
    $apiToken = $vars['api_token'];
    $accountId = $vars['cf_account_id'];
    $apiClient = new ApiClient($apiToken);

    $moduleLink = 'index.php?m=dnsmanager';
    $isAdmin = false;

    // Handle Deleting Zone
    if ($action == 'delete_zone') {
        $id = (int) $_GET['id'];
        $zone = Capsule::table('mod_cf_zones')->where('id', $id)->where('userid', $userid)->first();
        if ($zone) {
            try {
                $deleteFromCf = isset($vars['delete_from_cloudflare']) && ($vars['delete_from_cloudflare'] === 'on' || $vars['delete_from_cloudflare'] === 'yes');
                if ($deleteFromCf) {
                    $apiClient->deleteZone($zone->cf_zone_id);
                }
            } catch (\Exception $e) {
                header("Location: $moduleLink&error=" . urlencode("Cloudflare Deletion Failed: " . $e->getMessage()));
                exit;
            }
            Capsule::table('mod_cf_zones')->where('id', $id)->where('userid', $userid)->delete();
        }
        header("Location: $moduleLink&success=zone_deleted");
        exit;
    }

    $zones = Capsule::table('mod_cf_zones')->where('userid', $userid)->get();

    // Handle Adding New Zone
    if ($action == 'add_zone' && $_POST) {
        $domain = trim(strtolower($_POST['domain']));

        if (empty($apiToken) || empty($accountId)) {
            return array(
                'vars' => array('zones' => $zones, 'error' => 'Configuration Error: Please ensure Cloudflare API Token and Account ID are set in the module configuration and "Save Changes" was clicked.'),
                'templatefile' => 'templates/clientarea.tpl'
            );
        }

        try {
            $cfZone = $apiClient->createZone($domain, trim($accountId));
            Capsule::table('mod_cf_zones')->insert([
                'userid' => $userid,
                'domain' => $domain,
                'cf_zone_id' => $cfZone['id'],
                'status' => 'Pending',
                'nameservers' => json_encode($cfZone['name_servers']),
                'created_at' => date('Y-m-d H:i:s'),
            ]);
            header("Location: index.php?m=dnsmanager&success=zone_added");
            exit;
        } catch (\Exception $e) {
            return [
                'vars' => ['zones' => $zones, 'error' => $e->getMessage()],
                'templatefile' => 'templates/clientarea.tpl'
            ];
        }
    }

    // Handle Nameserver Verification
    if ($action == 'verify_ns') {
        $id = (int) $_GET['id'];
        $zone = Capsule::table('mod_cf_zones')->where('id', $id)->where('userid', $userid)->first();
        if ($zone) {
            try {
                $apiClient->verifyNameservers($zone->cf_zone_id);
                // We'll also update DB status by checking the zone status
                $cfDetails = $apiClient->getZone($zone->cf_zone_id);
                if ($cfDetails['status'] == 'active') {
                    Capsule::table('mod_cf_zones')->where('id', $id)->update(['status' => 'Active', 'last_checked' => date('Y-m-d H:i:s')]);
                }
                header("Location: index.php?m=dnsmanager&action=manage_dns&id=$id&success=ns_check_initiated");
                exit;
            } catch (\Exception $e) {
                header("Location: index.php?m=dnsmanager&action=manage_dns&id=$id&error=" . urlencode($e->getMessage()));
                exit;
            }
        }
    }

    // Handle DNS Record Management
    if ($action == 'manage_dns') {
        $id = (int) $_GET['id'];
        $zone = Capsule::table('mod_cf_zones')->where('id', $id)->where('userid', $userid)->first();
        if (!$zone) {
            header("Location: index.php?m=dnsmanager");
            exit;
        }

        try {
            // Processing DNS Actions
            if (isset($_POST['dns_action'])) {
                $dnsAction = $_POST['dns_action'];
                if ($dnsAction == 'add') {
                    $apiClient->addDnsRecord($zone->cf_zone_id, [
                        'type' => $_POST['type'],
                        'name' => $_POST['name'],
                        'content' => $_POST['content'],
                        'ttl' => (int) ($_POST['ttl'] ?: 1),
                        'proxied' => (bool) $_POST['proxied'],
                        'priority' => (int) $_POST['priority']
                    ]);
                } elseif ($dnsAction == 'edit') {
                    $recordId = $_POST['record_id'];
                    $recordType = $_POST['type'];

                    $data = [
                        'type' => $recordType,
                        'name' => $_POST['name'],
                        'content' => $_POST['content'],
                        'ttl' => (int) ($_POST['ttl'] ?: 1),
                    ];

                    // Proxied only for supported types (A, AAAA, CNAME)
                    $proxiableTypes = ['A', 'AAAA', 'CNAME'];
                    if (in_array($recordType, $proxiableTypes)) {
                        $data['proxied'] = (bool) $_POST['proxied'];
                    } else {
                        $data['proxied'] = false;
                    }

                    // Priority only for MX and SRV
                    if (in_array($recordType, ['MX', 'SRV'])) {
                        $data['priority'] = (int) $_POST['priority'];
                    }

                    $apiClient->updateDnsRecord($zone->cf_zone_id, $recordId, $data);
                } elseif ($dnsAction == 'delete') {
                    $apiClient->deleteDnsRecord($zone->cf_zone_id, $_POST['record_id']);
                } elseif ($dnsAction == 'toggle_proxy') {
                    $apiClient->updateDnsRecord($zone->cf_zone_id, $_POST['record_id'], [
                        'proxied' => !(bool) $_POST['current_proxy'],
                        'type' => $_POST['type'], // Required for update
                        'name' => $_POST['name'],
                        'content' => $_POST['content'],
                        'ttl' => (int) ($_POST['ttl'] ?: 1)
                    ]);
                }
                header("Location: index.php?m=dnsmanager&action=manage_dns&id=$id&success=dns_updated");
                exit;
            }

            // Import Logic
            if (isset($_FILES['import_file'])) {
                $file = $_FILES['import_file'];
                $ext = pathinfo($file['name'], PATHINFO_EXTENSION);
                $records = [];
                if ($ext == 'csv') {
                    $records = DnsParser::parseCsv($file['tmp_name']);
                } elseif ($ext == 'txt' || $ext == 'zone') {
                    $records = DnsParser::parseZoneFile($file['tmp_name']);
                }

                $count = 0;
                foreach ($records as $rec) {
                    try {
                        $apiClient->addDnsRecord($zone->cf_zone_id, $rec);
                        $count++;
                    } catch (\Exception $e) { /* skip duplicates or errors */
                    }
                }
                header("Location: index.php?m=dnsmanager&action=manage_dns&id=$id&success=imported&count=$count");
                exit;
            }

            $records = $apiClient->getDnsRecords($zone->cf_zone_id);
            return array(
                'vars' => array(
                    'zone' => $zone,
                    'records' => $records,
                    'nameservers' => json_decode($zone->nameservers, true),
                    'success' => isset($_GET['success']) ? $_GET['success'] : '',
                    'error' => isset($_GET['error']) ? $_GET['error'] : '',
                    'import_count' => isset($_GET['count']) ? $_GET['count'] : 0,
                    'accent_color' => isset($vars['accent_color']) && $vars['accent_color'] ? $vars['accent_color'] : '#16a34a',
                    'theme_mode' => isset($vars['theme_mode']) && $vars['theme_mode'] ? $vars['theme_mode'] : 'auto',
                    'module_link' => $moduleLink,
                    'isAdmin' => $isAdmin,
                ),
                'templatefile' => 'templates/manage_dns.tpl'
            );
        } catch (\Exception $e) {
            return array(
                'vars' => array('zones' => $zones, 'error' => $e->getMessage()),
                'templatefile' => 'templates/clientarea.tpl'
            );
        }
    }

    // --- Sub-Page Logic (SSL, Security, Speed, AI, Firewall) ---
    $subPages = ['manage_ssl', 'manage_security', 'manage_speed', 'manage_ai', 'manage_firewall'];
    if (in_array($action, $subPages)) {
        $id = (int) $_GET['id'];
        $zone = Capsule::table('mod_cf_zones')->where('id', $id)->where('userid', $userid)->first();

        if (!$zone) {
            header("Location: $moduleLink");
            exit;
        }

        try {
            // Check for API Configuration
            if (empty($apiToken) || empty($accountId)) {
                throw new \Exception('Module configuration missing API Token or Account ID.');
            }

            // Common variables for sub-pages
            $pageVars = [
                'zone' => $zone,
                'module_link' => $moduleLink,
                'isAdmin' => $isAdmin,
                'accent_color' => isset($vars['accent_color']) ? $vars['accent_color'] : '#16a34a',
                'theme_mode' => isset($vars['theme_mode']) ? $vars['theme_mode'] : 'auto',
                'active_tab' => str_replace('manage_', '', $action)
            ];

            // If zone is not active, return the template with zone data only (no API calls).
            // The template will display a "domain pending" message.
            if ($zone->status !== 'Active') {
                $templateMap = [
                    'manage_ssl' => 'templates/manage_ssl.tpl',
                    'manage_security' => 'templates/manage_security.tpl',
                    'manage_speed' => 'templates/manage_speed.tpl',
                    'manage_ai' => 'templates/manage_ai.tpl',
                    'manage_firewall' => 'templates/manage_firewall.tpl',
                ];
                return ['vars' => $pageVars, 'templatefile' => $templateMap[$action]];
            }

            // 1. SSL/TLS
            if ($action == 'manage_ssl') {
                if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['ssl_setting'])) {
                    $apiClient->changeSslSetting($zone->cf_zone_id, $_POST['ssl_setting']);
                    header("Location: $moduleLink&action=manage_ssl&id=$id&success=updated");
                    exit;
                }
                $ssl = $apiClient->getZoneSetting($zone->cf_zone_id, 'ssl');
                $pageVars['ssl_setting'] = $apiClient->normalizeSslValue($ssl['value']);
                return ['vars' => $pageVars, 'templatefile' => 'templates/manage_ssl.tpl'];
            }

            // 2. Security
            if ($action == 'manage_security') {
                if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['security_level'])) {
                    $apiClient->changeSecurityLevel($zone->cf_zone_id, $_POST['security_level']);
                    header("Location: $moduleLink&action=manage_security&id=$id&success=updated");
                    exit;
                }
                $sec = $apiClient->getZoneSetting($zone->cf_zone_id, 'security_level');
                $pageVars['security_level'] = $sec['value'];
                return ['vars' => $pageVars, 'templatefile' => 'templates/manage_security.tpl'];
            }

            // 3. Speed & Caching
            if ($action == 'manage_speed') {
                if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['purge_cache'])) {
                    $apiClient->purgeCache($zone->cf_zone_id, true);
                    header("Location: $moduleLink&action=manage_speed&id=$id&success=purged");
                    exit;
                }
                return ['vars' => $pageVars, 'templatefile' => 'templates/manage_speed.tpl'];
            }

            // 4. AI Crawl Control
            if ($action == 'manage_ai') {
                if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['toggle_ai'])) {
                    try {
                        $current = $_POST['current_state'];
                        $newVal = ($current == 'on' || $current == '1') ? false : true;
                        $apiClient->changeBotFightMode($zone->cf_zone_id, $newVal);
                        header("Location: $moduleLink&action=manage_ai&id=$id&success=updated");
                        exit;
                    } catch (\Exception $e) {
                        header("Location: $moduleLink&action=manage_ai&id=$id&error=" . urlencode($e->getMessage()));
                        exit;
                    }
                }
                $bot = $apiClient->getBotManagement($zone->cf_zone_id);
                $pageVars['ai_mode'] = (!empty($bot['fight_mode'])) ? 'on' : 'off';
                $pageVars['error'] = isset($_GET['error']) ? $_GET['error'] : '';
                $pageVars['success'] = isset($_GET['success']) ? $_GET['success'] : '';
                return ['vars' => $pageVars, 'templatefile' => 'templates/manage_ai.tpl'];
            }

            // 5. Firewall Rules
            if ($action == 'manage_firewall') {
                if ($_SERVER['REQUEST_METHOD'] === 'POST') {
                    if (isset($_POST['add_rule'])) {
                        $apiClient->addFirewallRule($zone->cf_zone_id, $_POST['rule_action'], $_POST['description'], $_POST['expression']);
                        header("Location: $moduleLink&action=manage_firewall&id=$id&success=rule_added");
                        exit;
                    }
                    if (isset($_POST['delete_rule'])) {
                        $apiClient->deleteFirewallRule($zone->cf_zone_id, $_POST['rule_id']);
                        header("Location: $moduleLink&action=manage_firewall&id=$id&success=rule_deleted");
                        exit;
                    }
                }
                $rules = $apiClient->getFirewallRules($zone->cf_zone_id); // Returns array of rules
                $pageVars['rules'] = $rules;
                return ['vars' => $pageVars, 'templatefile' => 'templates/manage_firewall.tpl'];
            }

        } catch (\Exception $e) {
            return [
                'vars' => [
                    'zones' => isset($zones) ? $zones : [],
                    'error' => "Action Failed: " . $e->getMessage(),
                    'accent_color' => isset($vars['accent_color']) ? $vars['accent_color'] : '#16a34a',
                    'theme_mode' => isset($vars['theme_mode']) ? $vars['theme_mode'] : 'auto',
                    'module_link' => $moduleLink,
                ],
                'templatefile' => 'templates/clientarea.tpl'
            ];
        }
    }

    return array(
        'vars' => array(
            'zones' => $zones,
            'success' => isset($_GET['success']) ? $_GET['success'] : '',
            'error' => isset($_GET['error']) ? $_GET['error'] : '',
            'accent_color' => $vars['accent_color'] ? $vars['accent_color'] : '#16a34a',
            'theme_mode' => $vars['theme_mode'] ? $vars['theme_mode'] : 'auto',
            'module_link' => $moduleLink,
            'isAdmin' => $isAdmin,
        ),
        'templatefile' => 'templates/clientarea.tpl'
    );
}
