<?php

namespace CloudflareDnsManager;

class ApiClient
{
    private $apiToken;
    private $apiUrl = 'https://api.cloudflare.com/client/v4/';

    public function __construct($apiToken)
    {
        $this->apiToken = trim($apiToken);
    }

    private function request($endpoint, $method = 'GET', $data = [])
    {
        $ch = curl_init();
        curl_setopt($ch, CURLOPT_URL, $this->apiUrl . $endpoint);
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_CUSTOMREQUEST, $method);
        curl_setopt($ch, CURLOPT_TIMEOUT, 30);

        $headers = [
            'Authorization: Bearer ' . trim($this->apiToken),
            'Content-Type: application/json',
        ];

        // Ensure SSL verification is enabled for production
        curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, true);
        curl_setopt($ch, CURLOPT_SSL_VERIFYHOST, 2);

        if (!empty($data)) {
            $jsonData = json_encode($data);
            curl_setopt($ch, CURLOPT_POSTFIELDS, $jsonData);
            $headers[] = 'Content-Length: ' . strlen($jsonData);
        }

        curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);

        $response = curl_exec($ch);
        $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        $curlError = curl_error($ch);
        curl_close($ch);

        if ($curlError) {
            throw new \Exception("CURL Error: " . $curlError);
        }

        $decodedResponse = json_decode($response, true);

        if (!$decodedResponse || (isset($decodedResponse['success']) && !$decodedResponse['success'])) {
            $errorMsg = isset($decodedResponse['errors'][0]['message']) ? $decodedResponse['errors'][0]['message'] : 'Unknown Cloudflare API Error';
            $errorCode = isset($decodedResponse['errors'][0]['code']) ? $decodedResponse['errors'][0]['code'] : 0;
            throw new \Exception("Cloudflare API Error ($errorCode): $errorMsg");
        }

        return $decodedResponse['result'];
    }

    public function createZone($domain, $accountId)
    {
        return $this->request('zones', 'POST', [
            'name' => $domain,
            'account' => [
                'id' => $accountId
            ],
            'jump_start' => true,
        ]);
    }

    public function getZone($zoneId)
    {
        return $this->request("zones/$zoneId");
    }

    public function deleteZone($zoneId)
    {
        return $this->request("zones/$zoneId", 'DELETE');
    }

    public function getDnsRecords($zoneId)
    {
        return $this->request("zones/$zoneId/dns_records?per_page=100");
    }

    public function addDnsRecord($zoneId, $data)
    {
        return $this->request("zones/$zoneId/dns_records", 'POST', $data);
    }

    public function updateDnsRecord($zoneId, $recordId, $data)
    {
        return $this->request("zones/$zoneId/dns_records/$recordId", 'PUT', $data);
    }

    public function deleteDnsRecord($zoneId, $recordId)
    {
        return $this->request("zones/$zoneId/dns_records/$recordId", 'DELETE');
    }

    public function verifyNameservers($zoneId)
    {
        return $this->request("zones/$zoneId/activation_check", 'PUT');
    }

    /**
     * Scan for DNS records using Cloudflare's internal scanner if available
     * or use public DNS lookups for common records.
     */
    public function scanDnsRecords($domain)
    {
        // Cloudflare's API doesn't have a direct "scan" endpoint for existing records 
        // that returns them without adding them, but jump_start:true during zone creation does this.
        // For manual scan later, we'd need to use a 3rd party service or a list of common hostnames.
        return [];
    }
    public function getZoneSettings($zoneId)
    {
        return $this->request("zones/$zoneId/settings");
    }

    public function getZoneSetting($zoneId, $settingName)
    {
        return $this->request("zones/$zoneId/settings/$settingName");
    }

    public function updateZoneSetting($zoneId, $settingName, $value)
    {
        return $this->request("zones/$zoneId/settings/$settingName", 'PATCH', ['value' => $value]);
    }

    public function changeSslSetting($zoneId, $value)
    {
        // Value: off, flexible, full, full_strict
        return $this->updateZoneSetting($zoneId, 'ssl', $value);
    }

    public function changeSecurityLevel($zoneId, $value)
    {
        // Value: off, essentially_off, low, medium, high, under_attack
        return $this->updateZoneSetting($zoneId, 'security_level', $value);
    }

    public function normalizeSslValue($value)
    {
        $map = [
            'Off' => 'off',
            'Flexible' => 'flexible',
            'Full' => 'full',
            'Full (Strict)' => 'full_strict'
        ];
        return isset($map[$value]) ? $map[$value] : $value;
    }

    public function purgeCache($zoneId, $everything = true)
    {
        $data = $everything ? ['purge_everything' => true] : [];
        // Note: For partial purge, structure is different (files, tags, etc.)
        return $this->request("zones/$zoneId/purge_cache", 'POST', $data);
    }

    public function getFirewallRules($zoneId)
    {
        try {
            return $this->request("zones/$zoneId/firewall/rules");
        } catch (\Exception $e) {
            // Firewall rules API requires specific token permissions
            // Return empty array if auth fails so the page still loads
            if (strpos($e->getMessage(), 'Authentication') !== false || strpos($e->getMessage(), '10000') !== false) {
                return [];
            }
            throw $e;
        }
    }

    public function addFirewallRule($zoneId, $action, $description, $expression)
    {
        return $this->request("zones/$zoneId/firewall/rules", 'POST', [
            [
                'action' => $action,
                'description' => $description,
                'filter' => [
                    'expression' => $expression,
                    'paused' => false,
                ]
            ]
        ]);
    }

    public function deleteFirewallRule($zoneId, $ruleId)
    {
        return $this->request("zones/$zoneId/firewall/rules/$ruleId", 'DELETE');
    }

    /**
     * Get bot management settings for a zone.
     * Uses the /bot_management endpoint (not /settings/bot_fight_mode).
     */
    public function getBotManagement($zoneId)
    {
        try {
            return $this->request("zones/$zoneId/bot_management");
        } catch (\Exception $e) {
            // Return a default if API fails (e.g. plan doesn't support it)
            return ['fight_mode' => false];
        }
    }

    /**
     * Update bot management (AI Crawl Control).
     * Uses PATCH on /bot_management with fight_mode boolean.
     */
    public function changeBotFightMode($zoneId, $enabled)
    {
        // Cloudflare requires specific fields for bot management PUT
        $body = [
            'fight_mode' => $enabled,
            'enable_js' => true,
        ];
        if ($enabled) {
            $body['ai_bots_protection'] = 'block';
        }
        return $this->request("zones/$zoneId/bot_management", 'PUT', $body);
    }
}
