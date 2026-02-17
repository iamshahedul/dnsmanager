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
            <a class="nav-item nav-link active" href="{$module_link}&action=manage_security&id={$zone->id}">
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
            <h3 class="text-gradient mb-1">Security: {$zone->domain}</h3>
            <p class="text-muted small">Adjust the security level for your website.</p>
        </div>
    </div>

    {if $zone->status == 'Active'}
    {if $success == 'updated'}
        <div class="alert alert-glass alert-success"><i class="fas fa-check-circle mr-2"></i> Security level updated successfully.</div>
    {/if}

    <!-- Security Level Options -->
    <form method="post" action="{$module_link}&action=manage_security&id={$zone->id}">
        <div class="row">
            <div class="col-lg-4 col-md-6 mb-3">
                <label class="sec-option-card {if $security_level == 'off' || $security_level == 'essentially_off'}is-active{/if}">
                    <input type="radio" name="security_level" value="essentially_off" {if $security_level == 'essentially_off' || $security_level == 'off'}checked{/if} onchange="this.form.submit()">
                    <div class="sec-inner">
                        <div class="sec-icon-wrap off"><i class="fas fa-unlock-alt"></i></div>
                        <div class="sec-content">
                            <span class="sec-tag">DISABLED</span>
                            <span class="sec-label">Off</span>
                            <span class="sec-desc">Minimal security. Only the most threatening visitors are challenged.</span>
                        </div>
                        {if $security_level == 'off' || $security_level == 'essentially_off'}<div class="sec-check"><i class="fas fa-check-circle"></i></div>{/if}
                    </div>
                </label>
            </div>
            <div class="col-lg-4 col-md-6 mb-3">
                <label class="sec-option-card {if $security_level == 'low'}is-active{/if}">
                    <input type="radio" name="security_level" value="low" {if $security_level == 'low'}checked{/if} onchange="this.form.submit()">
                    <div class="sec-inner">
                        <div class="sec-icon-wrap low"><i class="fas fa-shield-alt"></i></div>
                        <div class="sec-content">
                            <span class="sec-tag">LOW</span>
                            <span class="sec-label">Low</span>
                            <span class="sec-desc">Challenges only the most threatening visitors.</span>
                        </div>
                        {if $security_level == 'low'}<div class="sec-check"><i class="fas fa-check-circle"></i></div>{/if}
                    </div>
                </label>
            </div>
            <div class="col-lg-4 col-md-6 mb-3">
                <label class="sec-option-card {if $security_level == 'medium'}is-active{/if}">
                    <input type="radio" name="security_level" value="medium" {if $security_level == 'medium'}checked{/if} onchange="this.form.submit()">
                    <div class="sec-inner">
                        <div class="sec-icon-wrap med"><i class="fas fa-shield-alt"></i></div>
                        <div class="sec-content">
                            <span class="sec-tag">RECOMMENDED</span>
                            <span class="sec-label">Medium</span>
                            <span class="sec-desc">Balanced security for most websites.</span>
                        </div>
                        {if $security_level == 'medium'}<div class="sec-check"><i class="fas fa-check-circle"></i></div>{/if}
                    </div>
                </label>
            </div>
        </div>
        <div class="row">
            <div class="col-lg-4 col-md-6 mb-3">
                <label class="sec-option-card {if $security_level == 'high'}is-active{/if}">
                    <input type="radio" name="security_level" value="high" {if $security_level == 'high'}checked{/if} onchange="this.form.submit()">
                    <div class="sec-inner">
                        <div class="sec-icon-wrap high"><i class="fas fa-user-shield"></i></div>
                        <div class="sec-content">
                            <span class="sec-tag">AGGRESSIVE</span>
                            <span class="sec-label">High</span>
                            <span class="sec-desc">Aggressive challenge rate. Best for high-risk sites.</span>
                        </div>
                        {if $security_level == 'high'}<div class="sec-check"><i class="fas fa-check-circle"></i></div>{/if}
                    </div>
                </label>
            </div>
            <div class="col-lg-4 col-md-6 mb-3">
                <label class="sec-option-card danger {if $security_level == 'under_attack'}is-active{/if}">
                    <input type="radio" name="security_level" value="under_attack" {if $security_level == 'under_attack'}checked{/if} onchange="this.form.submit()">
                    <div class="sec-inner">
                        <div class="sec-icon-wrap attack"><i class="fas fa-exclamation-triangle"></i></div>
                        <div class="sec-content">
                            <span class="sec-tag">EMERGENCY</span>
                            <span class="sec-label">I'm Under Attack</span>
                            <span class="sec-desc">Maximum protection. All visitors get an interstitial challenge page.</span>
                        </div>
                        {if $security_level == 'under_attack'}<div class="sec-check"><i class="fas fa-check-circle"></i></div>{/if}
                    </div>
                </label>
            </div>
        </div>
    </form>

    <div class="info-banner mt-3">
        <i class="fas fa-info-circle mr-2"></i> Higher security levels increase the frequency of challenges (CAPTCHAs) presented to visitors.
    </div>
    {else}
    <!-- Domain Pending Message -->
    <div class="alert alert-glass alert-warning" style="border-left: 4px solid #f59e0b; background: rgba(245,158,11,0.06); padding: 30px; text-align: center;">
        <div style="font-size: 2.5rem; margin-bottom: 15px;"><i class="fas fa-clock" style="color: #f59e0b;"></i></div>
        <h4 style="color: var(--text-main); font-weight: 700; margin-bottom: 10px;">Domain Not Yet Active</h4>
        <p style="color: var(--text-muted); margin-bottom: 15px;">
            Your domain <strong>{$zone->domain}</strong> is still pending activation on Cloudflare.
            Security settings will become available once the domain is fully connected and active.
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

/* Security Cards */
.sec-option-card { display: block; cursor: pointer; height: 100%; }
.sec-option-card input { display: none; }
.sec-inner {
    background: var(--card-bg); border: 1px solid var(--card-border); border-radius: 16px;
    padding: 24px; height: 100%; position: relative; transition: all 0.3s;
    display: flex; align-items: flex-start; gap: 16px;
    backdrop-filter: blur(15px); box-shadow: 0 4px 20px rgba(0,0,0,0.04);
}
.sec-option-card:hover .sec-inner { border-color: var(--accent-color); transform: translateY(-3px); box-shadow: 0 8px 30px rgba(0,0,0,0.08); }
.sec-option-card.is-active .sec-inner { border-color: var(--accent-color); background: var(--accent-soft); box-shadow: 0 8px 30px var(--accent-glow); }
.sec-option-card.danger.is-active .sec-inner { border-color: #ef4444; background: rgba(239,68,68,0.05); box-shadow: 0 8px 30px rgba(239,68,68,0.15); }

.sec-icon-wrap {
    width: 44px; height: 44px; border-radius: 12px; flex-shrink: 0;
    display: flex; align-items: center; justify-content: center; font-size: 1.1rem;
}
.sec-icon-wrap.off { background: #f1f5f9; color: #94a3b8; }
.sec-icon-wrap.low { background: rgba(59,130,246,0.1); color: #3b82f6; }
.sec-icon-wrap.med { background: var(--accent-soft); color: var(--accent-color); }
.sec-icon-wrap.high { background: rgba(245,158,11,0.1); color: #f59e0b; }
.sec-icon-wrap.attack { background: rgba(239,68,68,0.1); color: #ef4444; }
.sec-option-card.is-active .sec-icon-wrap { background: var(--accent-color); color: #fff; }
.sec-option-card.danger.is-active .sec-icon-wrap { background: #ef4444; color: #fff; }

.cf-dns-container.theme-dark .sec-icon-wrap.off { background: rgba(148,163,184,0.1); }

.sec-content { flex: 1; display: flex; flex-direction: column; gap: 4px; }
.sec-tag { font-size: 0.65rem; text-transform: uppercase; letter-spacing: 1.5px; color: var(--text-muted); font-weight: 600; }
.sec-label { font-weight: 700; font-size: 1.05rem; color: var(--text-main); }
.sec-desc { font-size: 0.82rem; color: var(--text-muted); line-height: 1.5; }
.sec-check { position: absolute; top: 16px; right: 16px; color: var(--accent-color); font-size: 1.2rem; }
.sec-option-card.danger .sec-check { color: #ef4444; }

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
