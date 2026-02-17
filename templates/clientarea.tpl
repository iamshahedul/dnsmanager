<div class="cf-dns-container theme-{$theme_mode} {if $isAdmin}admin-mode{/if}">
    <div class="row mb-4">
        <div class="col-md-12">
            <h2 class="text-gradient">DNS Manager</h2>
            <p class="text-muted">Manage your domains powered by Cloudflare's global network.</p>
        </div>
    </div>

    {if $success == 'zone_added'}
        <div class="alert alert-glass alert-success">Domain added successfully!</div>
    {elseif $success == 'zone_deleted'}
        <div class="alert alert-glass alert-info">Domain removed.</div>
    {/if}
    {if $error}
        <div class="alert alert-glass alert-danger">{$error}</div>
    {/if}

    <div class="card card-glass mb-4 overflow-hidden">
        <div class="card-body p-4">
            <h5 class="emerald-text mb-3">Add New Domain</h5>
            <form method="post" action="{$module_link}&action=add_zone">
                <div class="row">
                    <div class="col-md-9">
                        <input type="text" name="domain" class="form-control bg-darker border-emerald-soft py-4" placeholder="example.com" required style="border-radius: 8px; color: var(--text-main) !important;">
                    </div>
                    <div class="col-md-3">
                        <button class="btn btn-primary btn-block py-2" type="submit" style="height: 100%; border-radius: 8px;">
                            <i class="fas fa-plus mr-1"></i> Add Domain
                        </button>
                    </div>
                </div>
            </form>
        </div>
    </div>

    <div class="table-responsive border-0">
        <table class="table align-middle mb-0 table-custom">
            <thead class="table-header-custom">
                <tr>
                    <th class="pl-4">Domain</th>
                    <th>Status</th>
                    <th>Nameservers</th>
                    <th class="text-right pr-4">Actions</th>
                </tr>
            </thead>
            <tbody>
                {foreach from=$zones item=zone}
                <tr class="domain-row">
                    <td class="align-middle pl-4 py-3">
                        <span class="font-weight-bold" style="color: var(--text-main);">{$zone->domain}</span>
                    </td>
                    <td class="align-middle">
                        <span class="badge {if $zone->status == 'Active'}badge-success{else}badge-warning{/if}">
                            {$zone->status}
                        </span>
                    </td>
                    <td class="align-middle">
                        {if $zone->nameservers}
                            {assign var="ns" value=$zone->nameservers|json_decode}
                            <div class="ns-badges">
                                <div class="ns-badge copyable" data-copy="{$ns[0]}" title="Click to copy">
                                    <span class="ns-text">{$ns[0]}</span>
                                    <i class="far fa-copy ml-2 copy-icon"></i>
                                </div>
                                <div class="ns-badge copyable" data-copy="{$ns[1]}" title="Click to copy">
                                    <span class="ns-text">{$ns[1]}</span>
                                    <i class="far fa-copy ml-2 copy-icon"></i>
                                </div>
                            </div>
                        {else}
                            <span class="text-muted small">Not Available</span>
                        {/if}
                    </td>
                    <td class="text-right align-middle px-4">
                        <a href="{$module_link}&action=manage_dns&id={$zone->id}" class="btn btn-sm btn-primary px-4">Manage DNS</a>
                        <a href="{$module_link}&action=delete_zone&id={$zone->id}" class="btn btn-sm btn-glass text-danger ml-2" onclick="return confirm('Are you sure you want to remove this domain?')">
                            <i class="fas fa-trash-alt"></i>
                        </a>
                    </td>
                </tr>
                {foreachelse}
                <tr>
                    <td colspan="4" class="text-center py-5 text-muted">No domains added yet.</td>
                </tr>
                {/foreach}
            </tbody>
        </table>
    </div>
</div>

<style>
@import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&display=swap');

:root {
    --accent-color: {$accent_color};
    --accent-glow: {$accent_color}33; /* 20% opacity */
    --accent-soft: {$accent_color}1a; /* 10% opacity */
}

/* Theme-specific variables */
.cf-dns-container.theme-dark {
    --bg-main: #000000;
    --text-main: #ededed;
    --text-muted: #a1a1aa;
    --card-bg: #111111;
    --card-border: #27272a;
    --input-bg: #0a0a0a;
    --input-border: #27272a;
    --row-bg: #111111;
    --row-hover: #1c1c1c;
    --code-bg: #1c1c1c;
    --shadow-sm: 0 1px 2px 0 rgba(0, 0, 0, 0.5);
    --shadow-md: 0 4px 6px -1px rgba(0, 0, 0, 0.5), 0 2px 4px -1px rgba(0, 0, 0, 0.3);
    --shadow-lg: 0 10px 15px -3px rgba(0, 0, 0, 0.5), 0 4px 6px -2px rgba(0, 0, 0, 0.3);
}

.cf-dns-container.theme-light {
    --bg-main: #f8fafc;
    --text-main: #0f172a;
    --text-muted: #64748b;
    --card-bg: #ffffff;
    --card-border: rgba(0, 0, 0, 0.06);
    --card-border-soft: rgba(0, 0, 0, 0.03);
    --input-bg: #f1f5f9;
    --input-minimal-bg: #ffffff;
    --row-bg: #ffffff;
    --row-hover: rgba(22, 163, 74, 0.04);
    --code-bg: #f1f5f9;
    --code-color: var(--accent-color);
}



/* Admin specific tweaks (respecting theme) */
.cf-dns-container.admin-mode {
    min-height: 400px;
}

.cf-dns-container {
    font-family: 'Inter', sans-serif;
    color: var(--text-main);
}

.breadcrumb { display: none !important; }

@media (min-width: 992px) {
    .table-responsive { overflow-x: hidden !important; }
}

.bg-darker { background: var(--input-bg) !important; color: var(--text-main) !important; }
.cf-dns-container .text-gradient {
    color: var(--accent-color) !important;
    font-weight: 700;
}

.emerald-text { color: var(--accent-color) !important; }
.cf-dns-container .card-glass {
    background: var(--card-bg);
    backdrop-filter: blur(15px) saturate(180%);
    -webkit-backdrop-filter: blur(15px) saturate(180%);
    border: 1px solid var(--card-border);
    border-radius: 12px;
    box-shadow: 0 8px 32px 0 rgba(0, 0, 0, 0.1);
    margin-bottom: 20px;
}

.cf-dns-container.theme-dark .card-glass {
    box-shadow: 0 8px 32px 0 rgba(0, 0, 0, 0.4);
}

.table-header-custom th {
    border: none !important;
    text-transform: uppercase;
    font-size: 0.75rem;
    letter-spacing: 1px;
    color: var(--text-muted);
    padding: 15px 25px !important;
}

.domain-row {
    background: var(--row-bg);
    border: 1px solid var(--card-border);
    border-radius: 12px;
    transition: all 0.3s ease;
    margin-bottom: 10px;
}
.domain-row:hover {
    background: var(--row-hover);
    border-color: var(--accent-color);
}

.domain-row td {
    color: var(--text-main) !important;
}

.border-emerald-soft { border: 1px solid var(--accent-soft) !important; }
.border-emerald-thin { border: 1px solid var(--accent-soft) !important; }

.cf-dns-container .table-custom {
    background: transparent;
    border-collapse: separate;
    border-spacing: 0 10px;
    width: 100%;
}
.cf-dns-container .table-custom th {
    border: none;
    color: var(--text-muted);
    font-weight: 400;
    text-transform: uppercase;
    font-size: 11px;
    letter-spacing: 1px;
}
.cf-dns-container .table-custom tr {
    background: var(--row-bg);
    transition: transform 0.2s, background 0.2s;
    border: 1px solid var(--card-border);
}
.cf-dns-container .table-custom tr:hover {
    background: var(--row-hover);
    transform: translateY(-2px);
}
.cf-dns-container .table-custom td {
    border: none;
    padding: 15px;
    color: var(--text-main);
}
.cf-dns-container .table-custom tr td:first-child { border-radius: 10px 0 0 10px; }
.cf-dns-container .table-custom tr td:last-child { border-radius: 0 10px 10px 0; }

.badge {
    padding: 6px 12px;
    font-weight: 500;
    border-radius: 20px;
}
.badge-warning { background: rgba(243, 156, 18, 0.1); color: #f39c12; border: 1px solid rgba(243, 156, 18, 0.2); }
.badge-success { background: var(--accent-soft); color: var(--accent-color); border: 1px solid var(--accent-glow); }

.ns-badges {
    display: flex;
    flex-direction: column;
    gap: 6px;
}

.cf-dns-container .ns-badge {
    background: var(--input-minimal-bg);
    border: 1px solid var(--card-border-soft);
    color: var(--code-color);
    padding: 4px 12px;
    border-radius: 6px;
    font-family: 'Monaco', 'Consolas', monospace;
    font-size: 0.85rem;
    display: inline-flex;
    align-items: center;
    width: fit-content;
    transition: all 0.2s ease;
}

.cf-dns-container .ns-badge:hover {
    background: rgba(255, 255, 255, 0.05);
    border-color: var(--accent-color);
    transform: translateX(3px);
}

.input-group .form-control {
    height: calc(1.5em + 1.25rem + 2px);
    color: var(--text-main) !important;
}

.cf-dns-container .btn-primary {
    background-color: var(--accent-color);
    border-color: var(--accent-color);
}
.cf-dns-container .btn-primary:hover {
    background-color: var(--accent-color);
    filter: brightness(0.9);
    border-color: var(--accent-color);
}
.cf-dns-container .ns-badge.copyable {
    cursor: pointer;
    position: relative;
}

.cf-dns-container .copy-icon {
    font-size: 0.75rem;
    opacity: 0;
    transition: all 0.2s ease;
}

.cf-dns-container .ns-badge.copyable:hover .copy-icon {
    opacity: 0.6;
}

.cf-dns-container .copy-feedback {
    position: absolute;
    top: -30px;
    left: 50%;
    transform: translateX(-50%);
    background: var(--accent-color);
    color: #fff;
    padding: 2px 8px;
    border-radius: 4px;
    font-size: 0.7rem;
    font-weight: bold;
    pointer-events: none;
    animation: fadeInOut 1s ease forwards;
}

@keyframes fadeInOut {
    0% { opacity: 0; transform: translate(-50%, 5px); }
    20% { opacity: 1; transform: translate(-50%, 0); }
    80% { opacity: 1; transform: translate(-50%, 0); }
    100% { opacity: 0; transform: translate(-50%, -5px); }
}
</style>

<script>
document.addEventListener('DOMContentLoaded', function() {
    const copyableItems = document.querySelectorAll('.copyable');
    
    copyableItems.forEach(item => {
        item.addEventListener('click', function() {
            const textToCopy = this.getAttribute('data-copy');
            
            // Create a temporary textarea or use the Clipboard API
            if (navigator.clipboard) {
                navigator.clipboard.writeText(textToCopy).then(() => {
                    showFeedback(this);
                });
            } else {
                // Fallback for older browsers
                const el = document.createElement('textarea');
                el.value = textToCopy;
                document.body.appendChild(el);
                el.select();
                document.execCommand('copy');
                document.body.removeChild(el);
                showFeedback(this);
            }
        });
    });

    function showFeedback(element) {
        // Remove existing feedback if any
        const existing = element.querySelector('.copy-feedback');
        if (existing) existing.remove();

        const feedback = document.createElement('span');
        feedback.className = 'copy-feedback';
        feedback.innerText = 'Copied!';
        element.appendChild(feedback);
        
        // Remove after animation finishes
        setTimeout(() => feedback.remove(), 1000);
    }
});
</script>
