<style>.breadcrumb { display: none !important; }</style>
<div class="cf-dns-container theme-{$theme_mode} {if $isAdmin}admin-mode{/if}">
    <!-- Navigation Menu -->
    <div class="dns-nav-container mb-4">
        <div class="nav nav-pills nav-fill dns-nav" id="dns-tabs" role="tablist">
            <a class="nav-item nav-link active" href="{$module_link}&action=manage_dns&id={$zone->id}">
                <i class="fas fa-network-wired mr-2"></i> DNS Records
            </a>
            <a class="nav-item nav-link" href="{$module_link}&action=manage_ssl&id={$zone->id}">
                <i class="fas fa-lock mr-2"></i> SSL/TLS
            </a>
            <a class="nav-item nav-link" href="{$module_link}&action=manage_security&id={$zone->id}">
                <i class="fas fa-shield-alt mr-2"></i> Security
            </a>
            <a class="nav-item nav-link" href="{$module_link}&action=manage_speed&id={$zone->id}">
                <i class="fas fa-bolt mr-2"></i> Speed & Caching
            </a>
            <a class="nav-item nav-link" href="{$module_link}&action=manage_ai&id={$zone->id}">
                <i class="fas fa-robot mr-2"></i> AI Crawl
            </a>
            <a class="nav-item nav-link" href="{$module_link}&action=manage_firewall&id={$zone->id}">
                <i class="fas fa-fire mr-2"></i> Firewall
            </a>
            <a class="nav-item nav-link return-link" href="{$module_link}">
                <i class="fas fa-arrow-left mr-2"></i> Dashboard
            </a>
        </div>
    </div>

    <style>
    .dns-nav-container {
        background: var(--card-bg);
        border: 1px solid var(--card-border);
        border-radius: 12px;
        padding: 8px;
        backdrop-filter: blur(10px);
    }
    .dns-nav .nav-link {
        color: var(--text-muted);
        border-radius: 8px;
        padding: 10px 15px;
        font-weight: 500;
        transition: all 0.2s;
        font-size: 0.9rem;
    }
    .dns-nav .nav-link:hover {
        color: var(--text-main);
        background: var(--row-hover);
    }
    .dns-nav .nav-link.active {
        background: var(--accent-color);
        color: #fff;
        box-shadow: 0 4px 12px var(--accent-soft);
    }
    .dns-nav .nav-link.return-link {
        color: var(--text-muted);
        border-left: 1px solid var(--card-border);
        border-radius: 0 8px 8px 0;
        margin-left: 10px;
    }
    .dns-nav .nav-link.return-link:hover {
        color: #dc3545;
        background: rgba(220, 53, 69, 0.1);
    }
    .theme-dark .dns-nav-container {
        background: rgba(255, 255, 255, 0.03);
    }
    </style>

    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h3 class="text-gradient mb-1">{if $isAdmin}Admin: Manage DNS - {$zone->domain}{else}Manage DNS: {$zone->domain}{/if}</h3>
            <p class="text-muted small">Configure DNS records and Cloudflare settings.</p>
        </div>
    </div>



    {if $success == 'dns_updated'}
        <div class="alert alert-glass alert-success">DNS record updated successfully.</div>
    {elseif $success == 'imported'}
        <div class="alert alert-glass alert-success">Successfully imported {$import_count} records.</div>
    {elseif $success == 'ns_check_initiated'}
        <div class="alert alert-glass alert-info">Nameserver check initiated. It may take a few minutes to update.</div>
    {/if}
    {if $error}
        <div class="alert alert-glass alert-danger">{$error}</div>
    {/if}

    <div class="row">
        <div class="col-md-4">
            <div class="card card-glass mb-4 border-emerald-soft">
                <div class="card-body">
                    <h6 class="text-uppercase small font-weight-bold emerald-text mb-3">Cloudflare Nameservers</h6>
                    <div class="ns-box-custom mb-3">
                        {foreach from=$nameservers item=ns}
                        <div class="d-flex justify-content-between align-items-center mb-2 p-2 rounded" style="background: var(--input-bg); border: 1px solid var(--card-border);">
                            <span class="emerald-text font-weight-bold ml-2 small text-break">{$ns}</span>
                            <button type="button" class="btn btn-sm btn-icon" onclick="copyToClipboard('{$ns}', this)" title="Copy">
                                <i class="far fa-copy"></i>
                            </button>
                        </div>
                        {/foreach}
                    </div>
                    <div class="d-flex justify-content-between align-items-center">
                        <span class="badge {if $zone->status == 'Active'}badge-success{else}badge-warning{/if}">{$zone->status}</span>
                        <a href="{$module_link}&action=verify_ns&id={$zone->id}" class="btn btn-link btn-sm p-0 emerald-text">Check Now</a>
                    </div>
                </div>
            </div>

            <div class="card card-glass border-emerald-soft">
                <div class="card-body">
                    <h6 class="text-uppercase small font-weight-bold emerald-text mb-3">Import Records</h6>
                    <p class="small text-muted">Upload a BIND zone file (.txt / .zone) or CSV file.</p>
                    <form method="post" action="{$module_link}&action=manage_dns&id={$zone->id}" enctype="multipart/form-data">
                        <div class="file-input-wrapper mb-2">
                             <input type="file" name="import_file" id="importFile" required>
                             <label for="importFile" class="file-input-label">
                                <i class="fas fa-upload mr-2"></i> <span>Choose file...</span>
                             </label>
                        </div>
                        <button type="submit" class="btn btn-primary btn-block btn-sm">Upload & Import</button>
                    </form>
                </div>
            </div>
        </div>

        <div class="col-md-8">
             <div class="card card-glass mb-4 border-emerald-thin">
                <div class="card-body py-4">
                    <h6 class="text-uppercase small font-weight-bold mb-4" style="color: var(--text-muted);">
                        <i class="fas fa-plus-circle emerald-text-solid mr-1"></i> Add New Record
                    </h6>
                    <form method="post" action="{$module_link}&action=manage_dns&id={$zone->id}">
                        <input type="hidden" name="dns_action" value="add">
                        <div class="form-row align-items-end">
                            <div class="col-md-2 form-group">
                                <label class="small text-muted mb-2">Type</label>
                                <select name="type" class="form-control form-control-sm minimalist-input">
                                    <option value="A">A</option>
                                    <option value="AAAA">AAAA</option>
                                    <option value="CNAME">CNAME</option>
                                    <option value="MX">MX</option>
                                    <option value="TXT">TXT</option>
                                    <option value="SRV">SRV</option>
                                    <option value="CAA">CAA</option>
                                </select>
                            </div>
                            <div class="col-md-3 form-group">
                                <label class="small text-muted mb-2">Name</label>
                                <input type="text" name="name" class="form-control form-control-sm minimalist-input" placeholder="e.g. www" required>
                            </div>
                            <div class="col-md-5 form-group">
                                <label class="small text-muted mb-2">Content</label>
                                <input type="text" name="content" class="form-control form-control-sm minimalist-input" placeholder="IP or Target" required>
                            </div>
                            <div class="col-md-2 form-group">
                                <label class="small text-muted mb-2">Priority</label>
                                <input type="number" name="priority" class="form-control form-control-sm minimalist-input" value="0">
                            </div>
                        </div>
                        <div class="form-row align-items-center mt-3">
                            <div class="col-md-4 form-group mb-0">
                                <div class="custom-control custom-switch emerald-switch-minimal">
                                    <input type="checkbox" name="proxied" class="custom-control-input" id="proxySwitch" value="1" checked>
                                    <label class="custom-control-label small text-muted" for="proxySwitch">Cloudflare Proxy</label>
                                </div>
                            </div>
                            <div class="col-md-4 form-group mb-0">
                                <select name="ttl" class="form-control form-control-sm minimalist-input">
                                    <option value="1">Auto TTL (Recommended)</option>
                                    <option value="60">1 minute</option>
                                    <option value="300">5 minutes</option>
                                    <option value="3600">1 hour</option>
                                </select>
                            </div>
                            <div class="col-md-4 text-right">
                                <button type="submit" class="btn btn-emerald-solid btn-sm px-4">Save Record</button>
                            </div>
                        </div>
                    </form>
                </div>
            </div>

            <div class="table-responsive">
                <table class="table table-custom">
                    <thead>
                        <tr>
                            <th>Type</th>
                            <th>Name</th>
                            <th>Content</th>
                            <th>Proxy</th>
                            <th>TTL</th>
                            <th class="text-right">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        {foreach from=$records item=record}
                        <tr>
                            <td class="align-middle"><span class="badge badge-emerald-outline">{$record.type}</span></td>
                            <td class="align-middle">{$record.name}</td>
                            <td class="align-middle"><div class="text-truncate" style="max-width: 150px;" title="{$record.content}">{$record.content}</div></td>
                            <td class="align-middle text-center">
                                {if $record.proxiable}
                                   <form method="post" action="{$module_link}&action=manage_dns&id={$zone->id}">
                                       <input type="hidden" name="dns_action" value="toggle_proxy">
                                       <input type="hidden" name="record_id" value="{$record.id}">
                                       <input type="hidden" name="current_proxy" value="{$record.proxied}">
                                       <input type="hidden" name="type" value="{$record.type}">
                                       <input type="hidden" name="name" value="{$record.name}">
                                       <input type="hidden" name="content" value="{$record.content|escape}">
                                       <input type="hidden" name="ttl" value="{$record.ttl}">
                                       <button type="submit" class="btn btn-link btn-sm p-0 text-{if $record.proxied}orange{else}muted{/if}" title="{if $record.proxied}Proxied{else}DNS Only{/if}">
                                            <i class="fas fa-cloud fa-lg"></i>
                                       </button>
                                   </form>
                                {else}
                                    <span class="text-muted small">N/A</span>
                                {/if}
                            </td>
                            <td class="align-middle small">{if $record.ttl == 1}Auto{else}{$record.ttl}{/if}</td>
                            <td class="text-right align-middle">
                                <button type="button" class="btn btn-icon btn-sm emerald-text mr-2" 
                                    onclick="editDnsRecord({
                                        id: '{$record.id}',
                                        type: '{$record.type}',
                                        name: '{$record.name}',
                                        content: '{$record.content|escape:'javascript'}',
                                        ttl: '{$record.ttl}',
                                        proxied: '{$record.proxied}',
                                        priority: '{$record.priority}'
                                    })">
                                    <i class="fas fa-pencil-alt"></i>
                                </button>
                                <form method="post" action="{$module_link}&action=manage_dns&id={$zone->id}" onsubmit="return confirm('Are you sure?');" style="display:inline;">
                                    <input type="hidden" name="dns_action" value="delete">
                                    <input type="hidden" name="record_id" value="{$record.id}">
                                    <button type="submit" class="btn btn-icon btn-sm text-danger"><i class="fas fa-trash-alt"></i></button>
                                </form>
                            </td>
                        </tr>
                        {foreachelse}
                        <tr>
                            <td colspan="6" class="text-center py-5">
                                <p class="text-muted mb-0">No DNS records returned for Zone ID: <code>{$zone->cf_zone_id}</code></p>
                                {if $error}<div class="alert alert-danger mt-3">{$error}</div>{/if}
                            </td>
                        </tr>
                        {/foreach}
                </tbody>
                </table>
            </div>
            {if isset($record_count)}
            <p class="text-muted small mt-2">Showing {$record_count} records</p>
            {/if}
        </div>
    </div>

    <!-- Edit DNS Modal -->
    <div class="modal fade theme-{$theme_mode} {if $theme_mode == 'auto'}theme-auto{/if}" id="editDnsModal" tabindex="-1" role="dialog" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered" role="document">
            <div class="modal-content dns-premium-modal">
                <div class="modal-header">
                    <div class="header-content">
                        <h5 class="modal-title">Edit DNS Record</h5>
                        <p class="modal-subtitle">Update your DNS configuration for this record</p>
                    </div>
                </div>
                <form method="post" action="{$module_link}&action=manage_dns&id={$zone->id}">
                    <input type="hidden" name="dns_action" value="edit">
                    <input type="hidden" name="record_id" id="edit_record_id">
                    <div class="modal-body">
                        <div class="form-group-custom">
                            <label>Record Type</label>
                            <div class="input-wrapper">

                                <select name="type" id="edit_type" class="form-control-custom" onchange="toggleEditFields()">
                                    <option value="A">A (IPv4 Address)</option>
                                    <option value="AAAA">AAAA (IPv6 Address)</option>
                                    <option value="CNAME">CNAME (Alias)</option>
                                    <option value="MX">MX (Mail Server)</option>
                                    <option value="TXT">TXT (Text)</option>
                                    <option value="SRV">SRV (Service)</option>
                                    <option value="CAA">CAA (Certificate Authority Authentication)</option>
                                </select>
                            </div>
                        </div>
                        <div class="form-group-custom">
                            <label>Host Name</label>
                            <div class="input-wrapper">

                                <input type="text" name="name" id="edit_name" class="form-control-custom" required placeholder="e.g. @ or www">
                            </div>
                        </div>
                        <div class="form-group-custom">
                            <label>Points To (Content)</label>
                            <div class="input-wrapper">

                                <input type="text" name="content" id="edit_content" class="form-control-custom" required placeholder="e.g. 1.2.3.4">
                            </div>
                        </div>
                        <div class="row">
                            <div class="col-md-6" id="edit_priority_group">
                                <div class="form-group-custom">
                                    <label>Priority</label>
                                    <div class="input-wrapper">

                                        <input type="number" name="priority" id="edit_priority" class="form-control-custom">
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="form-group-custom">
                                    <label>TTL Settings</label>
                                    <div class="input-wrapper">

                                        <select name="ttl" id="edit_ttl" class="form-control-custom">
                                            <option value="1">Auto (Recommended)</option>
                                            <option value="60">1 minute</option>
                                            <option value="300">5 minutes</option>
                                            <option value="1800">30 minutes</option>
                                            <option value="3600">1 hour</option>
                                            <option value="86400">24 hours</option>
                                        </select>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="proxy-toggle-container mt-3" id="edit_proxy_group">
                            <div class="proxy-info">

                                <div>
                                    <span class="d-block font-weight-bold small">Cloudflare Proxy</span>
                                    <span class="d-block text-muted tiny">Performance and security features</span>
                                </div>
                            </div>
                            <div class="custom-control custom-switch emerald-switch-premium">
                                <input type="checkbox" name="proxied" class="custom-control-input" id="editProxySwitch" value="1">
                                <label class="custom-control-label" for="editProxySwitch"></label>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer-custom">
                        <button type="button" class="btn btn-cancel" data-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-save">Save Changes</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script>
function editDnsRecord(data) {
    $('#edit_record_id').val(data.id);
    $('#edit_type').val(data.type);
    $('#edit_name').val(data.name);
    $('#edit_content').val(data.content);
    $('#edit_priority').val(data.priority);
    $('#edit_ttl').val(data.ttl);
    $('#editProxySwitch').prop('checked', data.proxied === '1' || data.proxied === true);
    
    toggleEditFields();
    $('#editDnsModal').modal('show');
}

function toggleEditFields() {
    var type = $('#edit_type').val();
    
    // Toggle Priority
    if (type === 'MX' || type === 'SRV') {
        $('#edit_priority_group').show();
    } else {
        $('#edit_priority_group').hide();
    }
    
    // Toggle Proxy
    if (['A', 'AAAA', 'CNAME'].includes(type)) {
        $('#edit_proxy_group').show();
    } else {
        $('#edit_proxy_group').hide();
        $('#editProxySwitch').prop('checked', false);
    }
}

document.getElementById('importFile').onchange = function () {
    var fileName = this.value.split('\\').pop();
    this.nextElementSibling.querySelector('span').innerText = fileName ? fileName : "Choose file...";
};

function copyToClipboard(text, btn) {
    var dummy = document.createElement("textarea");
    document.body.appendChild(dummy);
    dummy.value = text;
    dummy.select();
    document.execCommand("copy");
    document.body.removeChild(dummy);

    var icon = btn.querySelector('i');
    var originalClass = icon.className;
    icon.className = 'fas fa-check text-success';
    setTimeout(function() {
        icon.className = originalClass;
    }, 2000);
}
</script>

{if $theme_mode == 'auto'}
<script>
(function() {
    var container = document.querySelector('.cf-dns-container.theme-auto');
    if (!container) return;
    function detectDark() {
        var el = document.documentElement, bd = document.body;
        if (el.getAttribute('data-theme') === 'dark') return true;
        if (bd.getAttribute('data-theme') === 'dark') return true;
        if (el.classList.contains('dark-mode') || el.classList.contains('dark')) return true;
        if (bd.classList.contains('dark-mode') || bd.classList.contains('dark')) return true;
        try { if (localStorage.getItem('lagom-theme-mode') === 'dark') return true; } catch(e) {}
        var bg = getComputedStyle(bd).backgroundColor;
        var m = bg.match(/\d+/g);
        if (m && m.length >= 3) { var lum = (parseInt(m[0])*299 + parseInt(m[1])*587 + parseInt(m[2])*114) / 1000; if (lum < 128) return true; }
        return false;
    }
    function applyTheme() {
        var elements = document.querySelectorAll('.cf-dns-container.theme-auto, .modal.theme-auto');
        elements.forEach(function(el) {
            // Keep theme-auto but toggle between light and dark
            var isDark = detectDark();
            el.classList.toggle('theme-dark', isDark);
            el.classList.toggle('theme-light', !isDark);
        });
    }
    applyTheme();
    var observer = new MutationObserver(applyTheme);
    observer.observe(document.body, { attributes: true, attributeFilter: ['class', 'data-theme'] });
    observer.observe(document.documentElement, { attributes: true, attributeFilter: ['class', 'data-theme'] });
})();
</script>
{/if}

<style>
@import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&display=swap');

.cf-dns-container {
    --accent-color: {$accent_color};
    --accent-glow: {$accent_color}33;
    --accent-soft: {$accent_color}1a;
}

/* Theme-specific variables */
.cf-dns-container.theme-dark {
    --bg-main: #000000;
    --text-main: #e0e0e0;
    --text-muted: #888;
    --card-bg: rgba(255, 255, 255, 0.05);
    --card-dark-bg: rgba(255, 255, 255, 0.03);
    --card-border: rgba(255, 255, 255, 0.1);
    --card-border-soft: rgba(255, 255, 255, 0.05);
    --input-bg: rgba(0, 0, 0, 0.2);
    --input-minimal-bg: rgba(255, 255, 255, 0.03);
    --row-bg: rgba(255, 255, 255, 0.03);
    --row-hover: rgba(255, 255, 255, 0.06);
    --code-color: #38ef7d;
}

.cf-dns-container.theme-light {
    --bg-main: #f8fafc;
    --text-main: #0f172a;
    --text-muted: #64748b;
    --card-bg: #ffffff;
    --card-dark-bg: #fdfdfd;
    --card-border: rgba(0, 0, 0, 0.06);
    --card-border-soft: rgba(0, 0, 0, 0.03);
    --input-bg: #f1f5f9;
    --input-minimal-bg: #ffffff;
    --row-bg: #ffffff;
    --row-bg: #ffffff;
    --row-hover: var(--accent-soft);
    --code-color: var(--accent-color);
}



.cf-dns-container {
    font-family: 'Inter', sans-serif;
    color: var(--text-main);
}
.cf-dns-container .breadcrumb { display: none !important; }

@media (min-width: 992px) {
    .cf-dns-container .table-responsive { overflow-x: hidden !important; }
}

.cf-dns-container .bg-darker { background: var(--input-bg) !important; color: var(--text-main) !important; }

.cf-dns-container .text-gradient {
    color: var(--accent-color) !important;
    font-weight: 800;
    letter-spacing: -1px;
}

.card-glass {
    background: var(--card-bg);
    backdrop-filter: blur(15px) saturate(180%);
    -webkit-backdrop-filter: blur(15px) saturate(180%);
    border: 1px solid var(--card-border);
    border-radius: 12px;
    box-shadow: 0 8px 32px 0 rgba(0, 0, 0, 0.1);
}
.cf-dns-container.theme-dark .card-glass {
    box-shadow: 0 8px 32px 0 rgba(0, 0, 0, 0.4);
}
.border-emerald-soft { border: 1px solid var(--accent-soft) !important; }
.border-emerald-thin { border: 1px solid var(--accent-glow) !important; }

.cf-dns-container .emerald-text { color: var(--accent-color) !important; }
.cf-dns-container .emerald-text-solid { color: var(--accent-color) !important; }

.minimalist-input {
    background: var(--input-minimal-bg) !important;
    border: 1px solid var(--card-border) !important;
    color: var(--text-main) !important;
    border-radius: 6px !important;
    font-size: 13px !important;
    height: 38px !important;
}
.minimalist-input:focus {
    border-color: var(--accent-color) !important;
    box-shadow: 0 0 0 2px var(--accent-soft) !important;
}

.btn-emerald-solid {
    background: var(--accent-color);
    border: none;
    color: #fff;
    font-weight: 500;
    border-radius: 6px;
    transition: opacity 0.2s ease;
}
.btn-emerald-solid:hover { opacity: 0.9; color: #fff; }

.emerald-switch-minimal .custom-control-input:checked ~ .custom-control-label::before {
    background-color: var(--accent-color);
    border-color: var(--accent-color);
}

.btn-glass {
    background: var(--card-bg);
    color: var(--text-main);
    border: 1px solid var(--card-border);
    border-radius: 8px;
}
.btn-glass:hover { background: var(--row-hover); color: var(--text-main); }

.ns-box { background: var(--input-bg); border-radius: 8px; padding: 10px; }
.ns-item code { color: var(--code-color); background: transparent; font-size: 12px; }

.table-custom { background: transparent; border-collapse: separate; border-spacing: 0 8px; width: 100%; }
.table-custom th { border: none; color: var(--text-muted); font-weight: 400; text-transform: uppercase; font-size: 10px; letter-spacing: 1px; }
.table-custom tr { background: var(--row-bg); transition: transform 0.2s; }
.table-custom tr:hover { background: var(--row-hover); transform: translateX(4px); }
.table-custom td { border: none; padding: 10px 15px; }

.cf-dns-container .badge { padding: 4px 10px; font-weight: 500; border-radius: 20px; font-size: 10px; }
.cf-dns-container .badge-warning { background: rgba(243, 156, 18, 0.1); color: #f39c12; border: 1px solid rgba(243, 156, 18, 0.2); }
.alert-glass {
    background: var(--card-bg);
    backdrop-filter: blur(10px);
    border: 1px solid var(--card-border);
    color: var(--text-main);
    border-radius: 10px;
    box-shadow: 0 4px 15px rgba(0,0,0,0.05);
}
.alert-glass.alert-success { border-left: 4px solid #28a745; }
.alert-glass.alert-danger { border-left: 4px solid #dc3545; }
.alert-glass.alert-info { border-left: 4px solid #17a2b8; }

.cf-dns-container.theme-dark .alert-glass {
    background: rgba(255, 255, 255, 0.05);
    color: #fff;
    box-shadow: 0 4px 15px rgba(0,0,0,0.2);
}
.cf-dns-container .badge-success { background: var(--accent-soft); color: var(--accent-color); border: 1px solid var(--accent-glow); }
.cf-dns-container .badge-emerald-outline { background: transparent; color: var(--accent-color); border: 1px solid var(--accent-glow); }

.text-orange { color: #f39c12; }
.btn-icon { background: transparent; border: none; color: var(--text-muted); padding: 0 5px; transition: color 0.2s, transform 0.2s; }
.btn-icon:hover { transform: scale(1.15); color: var(--accent-color); }
.btn-icon.text-danger:hover { color: #dc3545 !important; }

.file-input-wrapper { position: relative; overflow: hidden; display: inline-block; width: 100%; }
.file-input-wrapper input[type=file] { position: absolute; left: 0; top: 0; opacity: 0; width: 100%; height: 100%; cursor: pointer; }
.file-input-label {
    display: block; padding: 8px 12px; background: var(--input-bg);
    border: 1px solid var(--card-border); border-radius: 8px;
    color: var(--text-muted); font-size: 12px; margin-bottom: 0;
}

/* --- Refined Premium DNS Modal --- */
.dns-premium-modal {
    background: rgba(255, 255, 255, 0.8) !important;
    border: 1px solid rgba(255, 255, 255, 0.3) !important;
    border-radius: 28px !important;
    box-shadow: 0 40px 80px rgba(0, 0, 0, 0.1) !important;
    overflow: hidden;
    backdrop-filter: blur(25px) saturate(180%);
    -webkit-backdrop-filter: blur(25px) saturate(180%);
}

.modal.theme-dark .dns-premium-modal {
    background: rgba(15, 23, 42, 0.8) !important;
    border: 1px solid rgba(255, 255, 255, 0.1) !important;
    box-shadow: 0 40px 80px rgba(0, 0, 0, 0.5) !important;
}

.dns-premium-modal .modal-header {
    padding: 30px 40px;
    border-bottom: 1px solid rgba(0,0,0,0.03);
    background: transparent;
}

.modal.theme-dark .dns-premium-modal .modal-header {
    border-bottom-color: rgba(255,255,255,0.05);
}

.dns-premium-modal .modal-title {
    font-size: 1.4rem;
    font-weight: 800;
    color: var(--text-main);
    letter-spacing: -0.5px;
}

.dns-premium-modal .modal-subtitle {
    font-size: 0.85rem;
    color: var(--text-muted);
    margin-top: 4px;
}

.close-btn {
    background: rgba(0,0,0,0.03);
    border: none;
    width: 38px;
    height: 38px;
    border-radius: 12px;
    color: var(--text-muted);
    transition: all 0.2s;
}

.modal.theme-dark .close-btn {
    background: rgba(255,255,255,0.05);
}

.close-btn:hover {
    background: #ef4444;
    color: white;
    transform: rotate(90deg);
}

.dns-premium-modal .modal-body {
    padding: 0 40px 30px;
}

/* Form Groups */
.form-group-custom {
    margin-bottom: 20px;
}

.form-group-custom label {
    font-size: 0.75rem;
    font-weight: 700;
    text-transform: uppercase;
    color: var(--text-muted);
    letter-spacing: 1px;
    margin-bottom: 8px;
    display: block;
}

.input-wrapper {
    position: relative;
    display: flex;
    align-items: center;
}



.form-control-custom {
    width: 100%;
    height: 52px;
    padding: 10px 20px;
    background: rgba(0,0,0,0.04) !important;
    border: 1.5px solid rgba(0,0,0,0.08) !important;
    border-radius: 14px !important;
    color: #1e293b !important; /* Rich dark for light mode */
    font-size: 0.95rem;
    font-weight: 500;
    transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
}

.modal.theme-dark .form-control-custom {
    background: rgba(255, 255, 255, 0.06) !important;
    border-color: rgba(255, 255, 255, 0.12) !important;
    color: #ffffff !important; /* Crystal white for dark mode */
}

.form-control-custom::placeholder {
    color: rgba(0,0,0,0.3) !important;
}

.modal.theme-dark .form-control-custom::placeholder {
    color: rgba(255,255,255,0.3) !important;
}

.modal.theme-dark .form-control-custom option {
    background-color: #1e293b !important;
    color: #ffffff !important;
}

.form-control-custom:focus {
    background: #fff !important;
    border-color: var(--accent-color) !important;
    box-shadow: 0 0 0 4px var(--accent-soft) !important;
    outline: none;
}

.modal.theme-dark .form-control-custom:focus {
    background: #1e293b !important;
}

/* Proxy Card - Refined with Shield */
.proxy-toggle-container {
    background: linear-gradient(135deg, #f8fafc 0%, #f1f5f9 100%);
    padding: 20px 24px;
    border-radius: 18px;
    border: 1px solid rgba(0,0,0,0.04);
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-top: 15px;
}

.modal.theme-dark .proxy-toggle-container {
    background: linear-gradient(135deg, #1e293b 0%, #0f172a 100%);
    border-color: rgba(255,255,255,0.04);
}

.proxy-info {
    display: flex;
    align-items: center;
    gap: 15px;
}

.proxy-info i {
    font-size: 22px;
    color: #f59e0b !important; /* Cloudflare Orange Shield */
    background: #fef3c7;
    width: 44px;
    height: 44px;
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: 12px;
    box-shadow: 0 4px 10px rgba(245, 158, 11, 0.15);
}

.modal.theme-dark .proxy-info i {
    background: rgba(245, 158, 11, 0.1);
}

.proxy-info .title {
    display: block;
    font-weight: 700;
    font-size: 0.95rem;
    color: var(--text-main);
}

.proxy-info .desc {
    display: block;
    font-size: 0.8rem;
    color: var(--text-muted);
}

/* --- Perfected Modern Toggle --- */
.emerald-switch-premium {
    position: relative;
    display: inline-flex;
    align-items: center;
    padding-left: 0 !important;
    margin: 0;
}

.emerald-switch-premium .custom-control-input {
    display: none !important; /* Fully hide default checkbox */
}

.emerald-switch-premium .custom-control-label {
    position: relative;
    margin-bottom: 0;
    cursor: pointer;
    vertical-align: middle;
    width: 52px;
    height: 28px;
    padding-left: 0 !important;
}

/* Reset Bootstrap overrides */
.emerald-switch-premium .custom-control-label::before,
.emerald-switch-premium .custom-control-label::after {
    position: absolute !important;
}

/* The Track */
.emerald-switch-premium .custom-control-label::before {
    content: '' !important;
    top: 0 !important;
    left: 0 !important;
    display: block !important;
    width: 52px !important;
    height: 28px !important;
    background-color: #cbd5e1 !important;
    border: none !important;
    border-radius: 100px !important;
    transition: all 0.3s ease !important;
    pointer-events: auto !important;
    box-shadow: inset 0 2px 4px rgba(0,0,0,0.05) !important;
}

.modal.theme-dark .emerald-switch-premium .custom-control-label::before {
    background-color: #334155 !important;
}

/* The Thumb (Handle) */
.emerald-switch-premium .custom-control-label::after {
    content: '' !important;
    top: 4px !important;
    left: 4px !important;
    width: 20px !important;
    height: 20px !important;
    background-color: #ffffff !important;
    border-radius: 50% !important;
    box-shadow: 0 3px 6px rgba(0,0,0,0.15) !important;
    transition: transform 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275) !important;
    border: none !important;
    transform: none !important;
}

/* Checked State Styles */
.emerald-switch-premium .custom-control-input:checked ~ .custom-control-label::before {
    background-color: var(--accent-color) !important;
}

.emerald-switch-premium .custom-control-input:checked ~ .custom-control-label::after {
    transform: translateX(24px) !important;
    background-color: #ffffff !important;
}

/* Footer & Buttons */
.modal-footer-custom {
    padding: 10px 40px 40px;
    display: flex;
    gap: 15px;
}

.btn-cancel {
    flex: 1;
    height: 50px;
    border-radius: 14px;
    background: #f1f5f9;
    border: none;
    color: #64748b;
    font-weight: 700;
    transition: all 0.2s;
}

.modal.theme-dark .btn-cancel {
    background: #1e293b;
    color: #94a3b8;
}

.btn-save {
    flex: 2;
    height: 50px;
    border-radius: 14px;
    background: var(--accent-color);
    border: none;
    color: white !important;
    font-weight: 700;
    box-shadow: 0 10px 20px var(--accent-soft);
    transition: all 0.2s;
}

.btn-save:hover {
    transform: translateY(-2px);
    opacity: 0.95;
    box-shadow: 0 15px 30px var(--accent-soft);
}
</style></style>
