<?php

namespace CloudflareDnsManager;

class Importer
{
    /**
     * Scans public DNS records for a domain.
     * Note: This is an simplified implementation using PHP's checkdnsrr and dns_get_record.
     */
    public function scanDns($domain)
    {
        $records = [];
        $commonSubdomains = ['www', 'mail', 'ftp', 'cpanel', 'webmail', 'autodiscover'];

        // Scan main domain A, AAAA, MX, TXT
        $types = [DNS_A, DNS_AAAA, DNS_MX, DNS_TXT];
        foreach ($types as $type) {
            $results = dns_get_record($domain, $type);
            if ($results) {
                foreach ($results as $res) {
                    $records[] = $this->formatRecord($res);
                }
            }
        }

        // Scan subdomains
        foreach ($commonSubdomains as $sub) {
            $hostname = $sub . '.' . $domain;
            $results = dns_get_record($hostname, DNS_A);
            if ($results) {
                foreach ($results as $res) {
                    $records[] = $this->formatRecord($res);
                }
            }
        }

        return $records;
    }

    private function formatRecord($res)
    {
        $type = $res['type'];
        $record = [
            'type' => $type,
            'name' => $res['host'],
            'ttl' => $res['ttl'],
        ];

        switch ($type) {
            case 'A':
                $record['content'] = $res['ip'];
                break;
            case 'AAAA':
                $record['content'] = $res['ipv6'];
                break;
            case 'MX':
                $record['content'] = $res['target'];
                $record['priority'] = $res['pri'];
                break;
            case 'TXT':
                $record['content'] = $res['txt'];
                break;
            case 'CNAME':
                $record['content'] = $res['target'];
                break;
        }

        return $record;
    }

    public function parseCsv($filePath)
    {
        $records = [];
        if (($handle = fopen($filePath, "r")) !== FALSE) {
            while (($data = fgetcsv($handle, 1000, ",")) !== FALSE) {
                // Assuming CSV format: name, type, content, ttl, priority, proxied
                $records[] = [
                    'name' => $data[0],
                    'type' => $data[1],
                    'content' => $data[2],
                    'ttl' => (int) ($data[3] ?? 1),
                    'priority' => (int) ($data[4] ?? 10),
                    'proxied' => (bool) ($data[5] ?? false),
                ];
            }
            fclose($handle);
        }
        return $records;
    }

    public function parseZoneFile($content)
    {
        // Simplified BIND zone file parser
        $records = [];
        $lines = explode("\n", $content);
        foreach ($lines as $line) {
            $line = trim($line);
            if (empty($line) || strpos($line, ';') === 0)
                continue;

            // Basic regex to match record lines: name TTL class type content
            if (preg_match('/^([^\s]+)\s+(\d+)?\s*(?:IN)?\s+([A-Z0-9]+)\s+(.+)$/i', $line, $matches)) {
                $records[] = [
                    'name' => $matches[1],
                    'type' => strtoupper($matches[3]),
                    'content' => $matches[4],
                    'ttl' => (int) ($matches[2] ?: 3600),
                ];
            }
        }
        return $records;
    }
}
