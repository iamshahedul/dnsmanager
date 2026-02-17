<?php

use WHMCS\Database\Capsule;
use CloudflareDnsManager\ApiClient;
use CloudflareDnsManager\DnsParser;

if (!defined("WHMCS")) {
    die("This file cannot be accessed directly");
}

require_once __DIR__ . '/lib/ApiClient.php';
require_once __DIR__ . '/lib/DnsParser.php';

function dnsmanager_admin_logic($vars)
{
    $action = isset($_REQUEST['action']) ? $_REQUEST['action'] : 'dashboard';
    $apiToken = $vars['api_token'];
    $accountId = $vars['cf_account_id'];
    $apiClient = new ApiClient($apiToken);

    // Admin Link
    $moduleLink = 'addonmodules.php?module=dnsmanager';
    $isAdmin = true;

    // Fetch all zones for admin (No userid filter)
    $zones = Capsule::table('mod_cf_zones')->get();

    // Handle Deleting Zone
    if ($action == 'delete_zone') {
        $id = (int) $_GET['id'];
        $zone = Capsule::table('mod_cf_zones')->where('id', $id)->first();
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
            Capsule::table('mod_cf_zones')->where('id', '=', $id)->delete();
        }
        header("Location: $moduleLink&success=zone_deleted");
        exit;
    }

    // Handle Adding New Zone
    if ($action == 'add_zone' && $_POST) {
        $domain = trim(strtolower($_POST['domain']));

        try {
            $cfZone = $apiClient->createZone($domain, trim($accountId));
            Capsule::table('mod_cf_zones')->insert([
                'userid' => 0,
                'domain' => $domain,
                'cf_zone_id' => $cfZone['id'],
                'status' => 'Pending',
                'nameservers' => json_encode($cfZone['name_servers']),
                'created_at' => date('Y-m-d H:i:s'),
            ]);
            header("Location: $moduleLink&success=zone_added");
            exit;
        } catch (\Exception $e) {
            return [
                'zones' => $zones,
                'error' => $e->getMessage(),
                'module_link' => $moduleLink,
                'isAdmin' => $isAdmin,
                'accent_color' => $vars['accent_color'] ?: '#16a34a',
                'theme_mode' => $vars['theme_mode'] ?: 'dark',
            ];
        }
    }

    // Handle Nameserver Verification
    if ($action == 'verify_ns') {
        $id = (int) $_GET['id'];
        $zone = Capsule::table('mod_cf_zones')->where('id', $id)->first();
        if ($zone) {
            try {
                $apiClient->verifyNameservers($zone->cf_zone_id);
                $cfDetails = $apiClient->getZone($zone->cf_zone_id);
                if ($cfDetails['status'] == 'active') {
                    Capsule::table('mod_cf_zones')->where('id', $id)->update(['status' => 'Active', 'last_checked' => date('Y-m-d H:i:s')]);
                }
                header("Location: $moduleLink&action=manage_dns&id=$id&success=ns_check_initiated");
                exit;
            } catch (\Exception $e) {
                header("Location: $moduleLink&action=manage_dns&id=$id&error=" . urlencode($e->getMessage()));
                exit;
            }
        }
    }

    // Handle DNS Record Management
    if ($action == 'manage_dns') {
        $id = (int) $_GET['id'];
        $zone = Capsule::table('mod_cf_zones')->where('id', $id)->first();
        if (!$zone) {
            header("Location: $moduleLink");
            exit;
        }

        try {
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
                    $apiClient->updateDnsRecord($zone->cf_zone_id, $_POST['record_id'], [
                        'type' => $_POST['type'],
                        'name' => $_POST['name'],
                        'content' => $_POST['content'],
                        'ttl' => (int) ($_POST['ttl'] ?: 1),
                        'proxied' => in_array($_POST['type'], ['A', 'AAAA', 'CNAME']) ? (bool) $_POST['proxied'] : false,
                        'priority' => in_array($_POST['type'], ['MX', 'SRV']) ? (int) $_POST['priority'] : 0
                    ]);
                } elseif ($dnsAction == 'delete') {
                    $apiClient->deleteDnsRecord($zone->cf_zone_id, $_POST['record_id']);
                } elseif ($dnsAction == 'toggle_proxy') {
                    $apiClient->updateDnsRecord($zone->cf_zone_id, $_POST['record_id'], [
                        'proxied' => !(bool) $_POST['current_proxy'],
                        'type' => $_POST['type'],
                        'name' => $_POST['name'],
                        'content' => $_POST['content'],
                        'ttl' => (int) ($_POST['ttl'] ?: 1)
                    ]);
                }
                header("Location: $moduleLink&action=manage_dns&id=$id&success=dns_updated");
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
                    } catch (\Exception $e) {
                    }
                }
                header("Location: $moduleLink&action=manage_dns&id=$id&success=imported&count=$count");
                exit;
            }

            $records = $apiClient->getDnsRecords($zone->cf_zone_id);
            if (!is_array($records)) {
                $records = [];
            }

            return [
                'isAdmin' => true,
                'module_link' => $moduleLink,
                'zone' => $zone,
                'records' => $records,
                'nameservers' => json_decode($zone->nameservers, true),
                'success' => isset($_GET['success']) ? $_GET['success'] : '',
                'error' => isset($_GET['error']) ? $_GET['error'] : '',
                'import_count' => isset($_GET['count']) ? $_GET['count'] : 0,
                'accent_color' => isset($vars['accent_color']) && $vars['accent_color'] ? $vars['accent_color'] : '#16a34a',
                'theme_mode' => isset($vars['theme_mode']) && $vars['theme_mode'] ? $vars['theme_mode'] : 'dark',
                'record_count' => count($records)
            ];
        } catch (\Exception $e) {
            return [
                'isAdmin' => true,
                'module_link' => $moduleLink,
                'zone' => $zone ?? null,
                'zones' => $zones,
                'records' => [],
                'error' => "API Error: " . $e->getMessage(),
                'accent_color' => $vars['accent_color'] ?: '#16a34a',
                'theme_mode' => $vars['theme_mode'] ?: 'dark',
            ];
        }
    }

    return [
        'isAdmin' => true,
        'module_link' => $moduleLink,
        'zones' => $zones,
        'success' => isset($_GET['success']) ? $_GET['success'] : '',
        'error' => isset($_GET['error']) ? $_GET['error'] : '',
        'accent_color' => isset($vars['accent_color']) && $vars['accent_color'] ? $vars['accent_color'] : '#16a34a',
        'theme_mode' => isset($vars['theme_mode']) && $vars['theme_mode'] ? $vars['theme_mode'] : 'dark',
    ];
}
