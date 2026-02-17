<?php
/**
 * Cloudflare DNS Manager WHMCS Addon Module
 *
 * @package    WHMCS
 * @author     Shahedul
 * @copyright  Copyright (c) 2026
 * @license    https://help.shahedul.com/license.html Shahedul Commercial License Agreement
 * @version    1.9.1
 */

if (!defined("WHMCS")) {
    die("This file cannot be accessed directly");
}

use WHMCS\Database\Capsule;

function dnsmanager_config()
{
    return [
        "name" => "DNS Manager",
        "description" => "Product-grade Cloudflare DNS management for WHMCS users.",
        "version" => "1.9.1",
        "author" => "<a href=\"https://help.shahedul.com\" target=\"_blank\">Shahedul</a>",
        "fields" => [
            "api_token" => [
                "FriendlyName" => "Cloudflare API Token",
                "Type" => "password",
                "Size" => "50",
                "Description" => "Enter your Cloudflare API Token (Required: Account > Zone:Edit, DNS:Edit).",
                "Default" => "",
            ],
            'master_email' => [
                'FriendlyName' => 'Cloudflare Account Email',
                'Type' => 'text',
                'Size' => '50',
                'Description' => 'The email address associated with your Cloudflare account.',
                'Default' => '',
            ],
            'cf_account_id' => [
                'FriendlyName' => 'Cloudflare Account ID',
                'Type' => 'text',
                'Size' => '50',
                'Description' => 'Your Cloudflare Account ID (Found in your Cloudflare dashboard URL or sidebar).',
                'Default' => '',
            ],
            'accent_color' => [
                'FriendlyName' => 'Accent Color',
                'Type' => 'text',
                'Size' => '10',
                'Description' => 'E.g. #16a34a (Default: Emerald Green)',
                'Default' => '#16a34a',
            ],
            'theme_mode' => [
                'FriendlyName' => 'Theme Mode',
                'Type' => 'dropdown',
                'Options' => [
                    'auto' => 'Auto (Follow Client Area Theme)',
                    'light' => 'Always Light',
                    'dark' => 'Always Dark',
                ],
                'Description' => 'Auto mode follows the client area theme (e.g. Lagom dark/light toggle).',
                'Default' => 'auto',
            ],
            'delete_from_cloudflare' => [
                'FriendlyName' => 'Delete from Cloudflare on Removal',
                'Type' => 'yesno',
                'Description' => 'Tick to automatically delete the domain from Cloudflare when it is removed from this module.',
                'Default' => '',
            ],
        ]
    ];
}

function dnsmanager_activate()
{
    try {
        if (!Capsule::schema()->hasTable('mod_cf_zones')) {
            Capsule::schema()->create('mod_cf_zones', function ($table) {
                $table->increments('id');
                $table->integer('userid');
                $table->string('domain')->unique();
                $table->string('cf_zone_id');
                $table->enum('status', ['Pending', 'Active'])->default('Pending');
                $table->text('nameservers');
                $table->timestamp('last_checked')->nullable();
                $table->timestamp('created_at')->useCurrent();
            });
        }
        return [
            'status' => 'success',
            'description' => 'Cloudflare DNS Manager has been activated successfully.',
        ];
    } catch (\Exception $e) {
        return [
            'status' => "error",
            'description' => 'Unable to create table mod_cf_zones: ' . $e->getMessage(),
        ];
    }
}

function dnsmanager_deactivate()
{
    // We usually don't drop tables on deactivation to prevent data loss.
    return [
        'status' => 'success',
        'description' => 'Cloudflare DNS Manager has been deactivated.',
    ];
}

function dnsmanager_output($vars)
{
    echo '<div style="padding: 20px; font-size: 16px;">Thank you for using this module.</div>';
}

function dnsmanager_clientarea($vars)
{
    try {
        require_once __DIR__ . '/clientarea.php';
        $result = dnsmanager_clientarea_logic($vars);
        if (empty($result)) {
            return [
                'vars' => ['error' => 'Function returned empty result'],
                'templatefile' => 'templates/clientarea.tpl'
            ];
        }
        return $result;
    } catch (\Exception $e) {
        return [
            'vars' => ['error' => 'Module Error: ' . $e->getMessage()],
            'templatefile' => 'templates/clientarea.tpl'
        ];
    } catch (\Error $e) {
        return [
            'vars' => ['error' => 'A fatal error occurred. Please try again later or contact support.'],
            'templatefile' => 'templates/clientarea.tpl'
        ];
    }
}
