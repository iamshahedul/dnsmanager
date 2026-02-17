<style>.breadcrumb { display: none !important; }</style>
<div class="cf-dns-container theme-{$theme_mode}">
    <!-- Navigation Menu -->
    <div class="dns-nav-container mb-4">
        <div class="nav nav-pills nav-fill dns-nav" id="dns-tabs" role="tablist">
            <a class="nav-item nav-link" href="{$module_link}&action=manage_dns&id={$zone->id}">
                <i class="fas fa-network-wired mr-2"></i> DNS Records
            </a>
            <a class="nav-item nav-link" href="{$module_link}&action=manage_ssl&id={$zone->id}">
                <i class="fas fa-lock mr-2"></i> SSL/TLS
            </a>
            <a class="nav-item nav-link" href="{$module_link}&action=manage_security&id={$zone->id}">
                <i class="fas fa-shield-alt mr-2"></i> Security
            </a>
            <a class="nav-item nav-link active" href="{$module_link}&action=manage_speed&id={$zone->id}">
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

    <!-- Page Header -->
    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h3 class="text-gradient mb-1">Speed & Caching: {$zone->domain}</h3>
            <p class="text-muted small">Manage your website's caching behavior and performance.</p>
        </div>
    </div>

    {if $zone->status == 'Active'}
    {if $success == 'purged'}
        <div class="alert alert-glass alert-success"><i class="fas fa-check-circle mr-2"></i> Cache purged successfully! Cloudflare is now serving fresh content.</div>
    {/if}

    <!-- Purge Cache Card -->
    <div class="card card-glass mb-4">
        <div class="card-body p-4">
            <div class="d-flex align-items-start">
                <div class="feature-icon-wrap purge mr-4">
                    <i class="fas fa-trash-alt"></i>
                </div>
                <div class="flex-grow-1">
                    <h5 class="font-weight-bold mb-1" style="color: var(--text-main);">Purge Everything</h5>
                    <p class="text-muted small mb-0">Clear all cached resources (images, CSS, JavaScript) from Cloudflare's edge network. Fresh content will be fetched from your origin server.</p>
                </div>
                <div class="ml-3">
                    <form method="post" action="{$module_link}&action=manage_speed&id={$zone->id}" onsubmit="return confirm('Are you sure you want to purge all cached files? This may temporarily increase load on your origin server.');">
                        <input type="hidden" name="purge_cache" value="true">
                        <button type="submit" class="btn btn-accent btn-purge">
                            <i class="fas fa-sync-alt mr-2"></i> Purge All Cache
                        </button>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <!-- Cache Info Cards -->
    <div class="row">
        <div class="col-md-4 mb-3">
            <div class="stat-card">
                <div class="stat-icon"><i class="fas fa-globe"></i></div>
                <div class="stat-label">CDN</div>
                <div class="stat-value emerald-text">Active</div>
                <div class="stat-desc">Cloudflare's global CDN is caching your static assets.</div>
            </div>
        </div>
        <div class="col-md-4 mb-3">
            <div class="stat-card">
                <div class="stat-icon"><i class="fas fa-server"></i></div>
                <div class="stat-label">Edge Servers</div>
                <div class="stat-value">310+</div>
                <div class="stat-desc">Data centers serving your content worldwide.</div>
            </div>
        </div>
        <div class="col-md-4 mb-3">
            <div class="stat-card">
                <div class="stat-icon"><i class="fas fa-tachometer-alt"></i></div>
                <div class="stat-label">Auto Minify</div>
                <div class="stat-value">Enabled</div>
                <div class="stat-desc">HTML, CSS, and JS are automatically compressed.</div>
            </div>
        </div>
    </div>

    <div class="info-banner mt-1">
        <i class="fas fa-lightbulb mr-2" style="color: var(--accent-color);"></i> <strong>Tip:</strong> Only purge cache when you've made changes to your site. Frequent purging can temporarily slow down your website for visitors.
    </div>
    {else}
    <!-- Domain Pending Message -->
    <div class="alert alert-glass alert-warning" style="border-left: 4px solid #f59e0b; background: rgba(245,158,11,0.06); padding: 30px; text-align: center;">
        <div style="font-size: 2.5rem; margin-bottom: 15px;"><i class="fas fa-clock" style="color: #f59e0b;"></i></div>
        <h4 style="color: var(--text-main); font-weight: 700; margin-bottom: 10px;">Domain Not Yet Active</h4>
        <p style="color: var(--text-muted); margin-bottom: 15px;">
            Your domain <strong>{$zone->domain}</strong> is still pending activation on Cloudflare.
            Speed & Caching features will become available once the domain is fully connected and active.
        </p>
        <p style="color: var(--text-muted); font-size: 0.85rem;">
            <i class="fas fa-info-circle mr-1"></i> Please update your domain's nameservers to Cloudflare's nameservers and wait for propagation.
        </p>
        <a href="{$module_link}&action=manage_dns&id={$zone->id}" class="btn btn-sm" style="background: var(--accent-color); color: #fff; border-radius: 8px; padding: 8px 20px; margin-top: 10px;">
            <i class="fas fa-arrow-left mr-2"></i> Back to DNS Records
        </a>
    </div>
    {/if}
</div>

<style>
@import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&display=swap');

.cf-dns-container {
    --accent-color: {$accent_color};
    --accent-glow: {$accent_color}33;
    --accent-soft: {$accent_color}1a;
}

.cf-dns-container.theme-dark {
    --bg-main: #000000; --text-main: #e0e0e0; --text-muted: #888;
    --card-bg: rgba(255,255,255,0.05); --card-border: rgba(255,255,255,0.1);
    --input-minimal-bg: rgba(255,255,255,0.03); --row-hover: rgba(255,255,255,0.06);
}
.cf-dns-container.theme-light {
    --bg-main: #f8fafc; --text-main: #0f172a; --text-muted: #64748b;
    --card-bg: #ffffff; --card-border: rgba(0,0,0,0.06);
    --input-minimal-bg: #ffffff; --row-hover: rgba(22,163,74,0.04);
}

.cf-dns-container { font-family: 'Inter', sans-serif; color: var(--text-main); }
.cf-dns-container .breadcrumb { display: none !important; }
.cf-dns-container .text-gradient { color: var(--accent-color) !important; font-weight: 800; letter-spacing: -1px; }
.cf-dns-container .emerald-text { color: var(--accent-color) !important; }

/* Nav */
.dns-nav-container { background: var(--card-bg); border: 1px solid var(--card-border); border-radius: 12px; padding: 8px; backdrop-filter: blur(10px); }
.dns-nav .nav-link { color: var(--text-muted); border-radius: 8px; padding: 10px 15px; font-weight: 500; transition: all 0.2s; font-size: 0.9rem; text-decoration: none; }
.dns-nav .nav-link:hover { color: var(--text-main); background: var(--row-hover); }
.dns-nav .nav-link.active { background: var(--accent-color); color: #fff !important; box-shadow: 0 4px 12px var(--accent-soft); }
.dns-nav .nav-link.return-link { color: var(--text-muted); border-left: 1px solid var(--card-border); border-radius: 0 8px 8px 0; margin-left: 10px; }
.dns-nav .nav-link.return-link:hover { color: #dc3545; background: rgba(220,53,69,0.1); }
.cf-dns-container.theme-dark .dns-nav-container { background: rgba(255,255,255,0.03); }

/* Alert */
.alert-glass { border: none; border-radius: 10px; padding: 14px 20px; font-size: 0.9rem; font-weight: 500; }
.alert-glass.alert-success { background: rgba(22,163,74,0.08); color: var(--accent-color); border-left: 4px solid var(--accent-color); }

/* Card Glass */
.card-glass {
    background: var(--card-bg); backdrop-filter: blur(15px) saturate(180%);
    border: 1px solid var(--card-border); border-radius: 16px;
    box-shadow: 0 8px 32px rgba(0,0,0,0.06);
}
.cf-dns-container.theme-dark .card-glass { box-shadow: 0 8px 32px rgba(0,0,0,0.4); }

/* Feature Icon */
.feature-icon-wrap {
    width: 56px; height: 56px; border-radius: 16px; flex-shrink: 0;
    display: flex; align-items: center; justify-content: center; font-size: 1.3rem;
}
.feature-icon-wrap.purge { background: rgba(239,68,68,0.08); color: #ef4444; }

/* Purge Button */
.btn-accent {
    background: var(--accent-color); color: #fff !important; border: none;
    font-weight: 600; border-radius: 10px; padding: 12px 24px;
    box-shadow: 0 6px 20px var(--accent-glow); transition: all 0.2s;
}
.btn-accent:hover { transform: translateY(-2px); box-shadow: 0 10px 30px var(--accent-glow); opacity: 0.95; }
.btn-purge { white-space: nowrap; }

/* Stat Cards */
.stat-card {
    background: var(--card-bg); border: 1px solid var(--card-border); border-radius: 16px;
    padding: 24px; text-align: center; transition: all 0.3s;
    backdrop-filter: blur(15px); box-shadow: 0 4px 20px rgba(0,0,0,0.04);
}
.stat-card:hover { transform: translateY(-3px); box-shadow: 0 8px 30px rgba(0,0,0,0.08); border-color: var(--accent-color); }
.stat-icon { font-size: 1.5rem; color: var(--accent-color); margin-bottom: 12px; }
.stat-label { font-size: 0.7rem; text-transform: uppercase; letter-spacing: 1.5px; color: var(--text-muted); font-weight: 600; margin-bottom: 6px; }
.stat-value { font-size: 1.3rem; font-weight: 800; color: var(--text-main); margin-bottom: 8px; }
.stat-desc { font-size: 0.8rem; color: var(--text-muted); line-height: 1.4; }

/* Info Banner */
.info-banner {
    background: var(--card-bg); border: 1px solid var(--card-border); border-radius: 12px;
    padding: 14px 20px; font-size: 0.85rem; color: var(--text-muted);
}
</style>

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
        container.classList.remove('theme-dark', 'theme-light', 'theme-auto');
        container.classList.add(detectDark() ? 'theme-dark' : 'theme-light');
    }
    applyTheme();
    var observer = new MutationObserver(applyTheme);
    observer.observe(document.body, { attributes: true, attributeFilter: ['class', 'data-theme'] });
    observer.observe(document.documentElement, { attributes: true, attributeFilter: ['class', 'data-theme'] });
})();
</script>
{/if}
