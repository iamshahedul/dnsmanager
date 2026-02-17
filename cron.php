<?php
/**
 * Cloudflare DNS Manager Cron Job
 * 
 * Check status of pending zones and update database.
 * Usage: php cron.php
 */

// Bootstrap WHMCS if possible, otherwise we need to load Capsule manually
// Assuming this script is run from the module directory
$whmcsRoot = dirname(dirname(dirname(__DIR__)));
require_once $whmcsRoot . '/init.php';
require_once __DIR__ . '/lib/ApiClient.php';

use WHMCS\Database\Capsule;
use CloudflareDnsManager\ApiClient;

// Fetch module configuration for API Token
$moduleVars = Capsule::table('tbladdonmodules')
    ->where('module', 'dnsmanager')
    ->pluck('value', 'setting')
    ->all();

$apiToken = $moduleVars['api_token'] ?? '';

if (empty($apiToken)) {
    die("Cloudflare API Token not configured in module settings.\n");
}

$apiClient = new ApiClient($apiToken);

// Get zones that are either Pending or haven't been checked in 1 hour
$zones = Capsule::table('mod_cf_zones')
    ->where('status', 'Pending')
    ->orWhere('last_checked', '<', date('Y-m-d H:i:s', strtotime('-1 hour')))
    ->get();

echo "Checking " . count($zones) . " zones...\n";

foreach ($zones as $zone) {
    echo "Processing {$zone->domain}... ";
    try {
        // Trigger activation check
        $apiClient->verifyNameservers($zone->cf_zone_id);

        // Fetch current status
        $cfZone = $apiClient->getZone($zone->cf_zone_id);
        $status = ucfirst($cfZone['status']); // 'active' -> 'Active'

        Capsule::table('mod_cf_zones')->where('id', $zone->id)->update([
            'status' => $status,
            'last_checked' => date('Y-m-d H:i:s'),
        ]);

        echo "Status: $status\n";
    } catch (\Exception $e) {
        echo "Error: " . $e->getMessage() . "\n";
    }
}

echo "Done.\n";
