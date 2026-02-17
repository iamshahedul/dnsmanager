<?php

namespace CloudflareDnsManager;

class DnsParser
{
    /**
     * Parse a CSV file into an array of DNS records.
     * Expected format: type,name,content,proxied,ttl,priority
     */
    public static function parseCsv($filePath)
    {
        $records = [];
        if (($handle = fopen($filePath, "r")) !== false) {
            // Skip header if it exists
            $firstLine = fgets($handle);
            if (!preg_match('/^(A|AAAA|CNAME|MX|TXT|SRV|CAA)/i', $firstLine)) {
                // Assume header, skip
            } else {
                rewind($handle);
            }

            while (($data = fgetcsv($handle, 1000, ",")) !== false) {
                if (count($data) < 3)
                    continue;

                $records[] = [
                    'type' => strtoupper(trim($data[0])),
                    'name' => trim($data[1]),
                    'content' => trim($data[2]),
                    'proxied' => isset($data[3]) ? (bool) $data[3] : false,
                    'ttl' => isset($data[4]) ? (int) $data[4] : 1, // 1 = auto
                    'priority' => isset($data[5]) ? (int) $data[5] : 0,
                ];
            }
            fclose($handle);
        }
        return $records;
    }

    /**
     * Parse a BIND zone file into an array of DNS records.
     * This is a simplified parser for common records.
     */
    public static function parseZoneFile($filePath)
    {
        $records = [];
        $content = file_get_contents($filePath);
        $lines = explode("\n", $content);

        foreach ($lines as $line) {
            $line = trim($line);
            if (empty($line) || strpos($line, ';') === 0)
                continue;

            // Simple regex for: name [ttl] [class] type content
            // e.g. "www 300 IN A 1.2.3.4"
            if (preg_match('/^([^\s]+)\s+(?:(\d+)\s+)?(?:IN\s+)?(A|AAAA|CNAME|MX|TXT|SRV|CAA)\s+(.+)$/i', $line, $matches)) {
                $type = strtoupper($matches[3]);
                $contentVal = trim($matches[4]);
                $priority = 0;

                if ($type === 'MX') {
                    $parts = preg_split('/\s+/', $contentVal);
                    $priority = (int) $parts[0];
                    $contentVal = $parts[1] ?? '';
                }

                $records[] = [
                    'type' => $type,
                    'name' => $matches[1],
                    'content' => $contentVal,
                    'proxied' => false,
                    'ttl' => (int) ($matches[2] ?? 1),
                    'priority' => $priority,
                ];
            }
        }
        return $records;
    }
}
