<style>.breadcrumb { display: none !important; }</style>
<div class="cf-dns-container theme-{$theme_mode}">
    <!-- Navigation Menu -->
    <div class="dns-nav-container mb-4">
        <div class="nav nav-pills nav-fill dns-nav" id="dns-tabs" role="tablist">
            <a class="nav-item nav-link" href="{$module_link}&action=manage_dns&id={$zone->id}">
                <i class="fas fa-network-wired mr-2"></i> DNS Records
            </a>
            <a class="nav-item nav-link active" href="{$module_link}&action=manage_ssl&id={$zone->id}">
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

    <!-- Page Header -->
    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h3 class="text-gradient mb-1">SSL/TLS: {$zone->domain}</h3>
            <p class="text-muted small">Encrypt communication to and from your website.</p>
        </div>
    </div>

    {if $zone->status == 'Active'}
    {if $success == 'updated'}
        <div class="alert alert-glass alert-success"><i class="fas fa-check-circle mr-2"></i> SSL/TLS setting updated successfully.</div>
    {/if}

    <!-- SSL Options -->
    <form method="post" action="{$module_link}&action=manage_ssl&id={$zone->id}">
        <div class="row">
            <div class="col-lg-3 col-md-6 mb-3">
                <label class="ssl-option-card {if $ssl_setting == 'off'}is-active{/if}">
                    <input type="radio" name="ssl_setting" value="off" {if $ssl_setting == 'off'}checked{/if} onchange="this.form.submit()">
                    <div class="ssl-inner">
                        <div class="ssl-icon-wrap"><i class="fas fa-unlock"></i></div>
                        <span class="ssl-label">Off</span>
                        <span class="ssl-desc">No encryption applied. All traffic served over HTTP.</span>
                        {if $ssl_setting == 'off'}<div class="ssl-check"><i class="fas fa-check-circle"></i></div>{/if}
                    </div>
                </label>
            </div>
            <div class="col-lg-3 col-md-6 mb-3">
                <label class="ssl-option-card {if $ssl_setting == 'flexible'}is-active{/if}">
                    <input type="radio" name="ssl_setting" value="flexible" {if $ssl_setting == 'flexible'}checked{/if} onchange="this.form.submit()">
                    <div class="ssl-inner">
                        <div class="ssl-icon-wrap"><i class="fas fa-lock-open"></i></div>
                        <span class="ssl-label">Flexible</span>
                        <span class="ssl-desc">Encrypts traffic between visitors and Cloudflare. Origin can use HTTP.</span>
                        {if $ssl_setting == 'flexible'}<div class="ssl-check"><i class="fas fa-check-circle"></i></div>{/if}
                    </div>
                </label>
            </div>
            <div class="col-lg-3 col-md-6 mb-3">
                <label class="ssl-option-card {if $ssl_setting == 'full'}is-active{/if}">
                    <input type="radio" name="ssl_setting" value="full" {if $ssl_setting == 'full'}checked{/if} onchange="this.form.submit()">
                    <div class="ssl-inner">
                        <div class="ssl-icon-wrap"><i class="fas fa-lock"></i></div>
                        <span class="ssl-label">Full</span>
                        <span class="ssl-desc">End-to-end encryption. Supports self-signed certificates at origin.</span>
                        {if $ssl_setting == 'full'}<div class="ssl-check"><i class="fas fa-check-circle"></i></div>{/if}
                    </div>
                </label>
            </div>
            <div class="col-lg-3 col-md-6 mb-3">
                <label class="ssl-option-card {if $ssl_setting == 'strict'}is-active{/if}">
                    <input type="radio" name="ssl_setting" value="strict" {if $ssl_setting == 'strict'}checked{/if} onchange="this.form.submit()">
                    <div class="ssl-inner">
                        <div class="ssl-icon-wrap"><i class="fas fa-shield-alt"></i></div>
                        <span class="ssl-label">Full (Strict)</span>
                        <span class="ssl-desc">Maximum security. Requires a valid, trusted SSL certificate at origin.</span>
                        {if $ssl_setting == 'strict'}<div class="ssl-check"><i class="fas fa-check-circle"></i></div>{/if}
                    </div>
                </label>
            </div>
        </div>
    </form>

    <div class="info-banner mt-3">
        <i class="fas fa-info-circle mr-2"></i> Changes may take a few minutes to propagate across Cloudflare's global network.
    </div>
    {else}
    <!-- Domain Pending Message -->
    <div class="alert alert-glass alert-warning" style="border-left: 4px solid #f59e0b; background: rgba(245,158,11,0.06); padding: 30px; text-align: center;">
        <div style="font-size: 2.5rem; margin-bottom: 15px;"><i class="fas fa-clock" style="color: #f59e0b;"></i></div>
        <h4 style="color: var(--text-main); font-weight: 700; margin-bottom: 10px;">Domain Not Yet Active</h4>
        <p style="color: var(--text-muted); margin-bottom: 15px;">
            Your domain <strong>{$zone->domain}</strong> is still pending activation on Cloudflare.
            SSL/TLS settings will become available once the domain is fully connected and active.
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

/* SSL Cards */
.ssl-option-card { display: block; cursor: pointer; height: 100%; }
.ssl-option-card input { display: none; }
.ssl-inner {
    background: var(--card-bg); border: 1px solid var(--card-border); border-radius: 16px;
    padding: 28px 22px; height: 100%; position: relative; transition: all 0.3s;
    display: flex; flex-direction: column; align-items: flex-start; gap: 12px;
    backdrop-filter: blur(15px); box-shadow: 0 4px 20px rgba(0,0,0,0.04);
}
.ssl-option-card:hover .ssl-inner { border-color: var(--accent-color); transform: translateY(-3px); box-shadow: 0 8px 30px rgba(0,0,0,0.08); }
.ssl-option-card.is-active .ssl-inner { border-color: var(--accent-color); background: var(--accent-soft); box-shadow: 0 8px 30px var(--accent-glow); }

.ssl-icon-wrap {
    width: 44px; height: 44px; border-radius: 12px;
    background: var(--accent-soft); color: var(--accent-color);
    display: flex; align-items: center; justify-content: center; font-size: 1.1rem;
}
.ssl-option-card.is-active .ssl-icon-wrap { background: var(--accent-color); color: #fff; }

.ssl-label { font-weight: 700; font-size: 1.05rem; color: var(--text-main); }
.ssl-desc { font-size: 0.82rem; color: var(--text-muted); line-height: 1.5; flex-grow: 1; }
.ssl-check { position: absolute; top: 16px; right: 16px; color: var(--accent-color); font-size: 1.2rem; }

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
