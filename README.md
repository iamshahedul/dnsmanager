# Cloudflare DNS Manager v1.9.1 - Installation Guide

Product-grade Cloudflare DNS management for WHMCS, providing a premium experience for managing DNS records directly from the client area.

## 🚀 Features
- **Full DNS Management**: Create, edit, and delete A, AAAA, CNAME, TXT, MX, and SRV records.
- **Premium UI**: Modern design with "Always Dark" or "Always Light" theme options.
- **Automated Sync**: Keep Cloudflare and WHMCS in sync via cron.
- **Flexible Cleanup**: Optional automatic deletion of zones from Cloudflare when removed from WHMCS.

## 📋 Requirements
- **WHMCS** (Compatible with modern versions)
- **Cloudflare Account**
- **Cloudflare API Token** with these specific permissions:
  | Type | Level | Permission | Purpose |
  | :--- | :--- | :--- | :--- |
  | **Account** | **DNS Views** | **Edit** | To manage DNS views |
  | **Account** | **DNS Settings** | **Edit** | To manage DNS settings |
  | **Zone** | **AI Crawl Control** | **Edit** | To manage AI crawler settings |
  | **Zone** | **Bot Management** | **Edit** | To manage bot protection |
  | **Zone** | **Cache Rules** | **Edit** | To manage caching rules |
  | **Zone** | **Cache Purge** | **Purge** | To purge cache |
  | **Zone** | **DNS** | **Edit** | To manage DNS records |
  | **Zone** | **Firewall Services** | **Edit** | To manage WAF and firewall |
  | **Zone** | **SSL and Certificates** | **Edit** | To manage SSL settings |
  | **Zone** | **Zone Settings** | **Edit** | To manage zone settings |
  | **Zone** | **Zone** | **Edit** | To add and remove domains |

- **Zone Resources**: 
  * Select **Include** -> **All zones from an account** -> **[Your Account Name]**.
  * *Important: Do not select "Specific Zone" or the module won't be able to add new domains.*

## 🛠 Installation Steps

### 1. Upload the Module
Upload the `dnsmanager` folder to your WHMCS directory:
`/modules/addons/`

So the final path should be:
`/your_whmcs_root/modules/addons/dnsmanager/`

### 2. Activate the Addon
1. Log in to your **WHMCS Admin Area**.
2. Navigate to **System Settings > Addon Modules** (or **Setup > Addon Modules** in older versions).
3. Find **DNS Manager** and click **Activate**.
4. Click **Configure** and set the permissions for the admin groups that should have access.

### 3. Configuration
Fill in the following details in the module configuration:
- **Cloudflare API Token**: Your generated API token.
- **Cloudflare Account Email**: The email associated with your Cloudflare account.
- **Cloudflare Account ID**: Found in your Cloudflare dashboard URL (the string after `dash.cloudflare.com/`).
- **Accent Color**: Customize the look (Default: Emerald Green `#16a34a`).
- **Theme Mode**: Choose "Auto (Follow Client Area Theme)", "Always Light", or "Always Dark". Auto mode follows the client area theme toggle (e.g. Lagom's dark/light switch).
- **Delete from Cloudflare on Removal**: Enable if you want domains wiped from Cloudflare when removed from the module.

### 4. Setup Cron Job
To keep zone statuses updated, set up a cron job to run every 5 minutes:

```bash
*/5 * * * * php /path/to/whmcs/modules/addons/dnsmanager/cron.php > /dev/null 2>&1
```
*Note: Replace `/path/to/whmcs/` with the actual absolute path to your WHMCS installation.*

### 5. Add Client Area Menu Link (Optional)
To make the DNS Manager easily accessible for your clients, you should add a custom link to your WHMCS client area navigation:
- **Link**: `https://yoursite.com/index.php?m=dnsmanager`
- *Note: Replace `yoursite.com` with your actual WHMCS domain.*

You can do this using a WHMCS Hook or a Menu Manager addon if you have one installed.

## ❓ Troubleshooting
- **Zones not appearing**: Ensure your API token has `Zone:Read` and `Zone:Edit` permissions.
- **Database Errors**: Ensure the `mod_cf_zones` table was created during activation. You can try deactivating and reactivating the module.
- **Styling issues**: Clear your WHMCS template cache in **Utilities > System > Cleanup**.

---
*Developed by [Shahedul](https://help.shahedul.com)*
