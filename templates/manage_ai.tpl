<style>.breadcrumb { display: none !important; }</style>
<div class="cf-dns-container theme-{$theme_mode}">
    <div class="dns-nav-container mb-4">
        <div class="nav nav-pills nav-fill dns-nav" id="dns-tabs" role="tablist">
            <a class="nav-item nav-link" href="{$module_link}&action=manage_dns&id={$zone->id}"><i class="fas fa-network-wired mr-2"></i> DNS Records</a>
            <a class="nav-item nav-link" href="{$module_link}&action=manage_ssl&id={$zone->id}"><i class="fas fa-lock mr-2"></i> SSL/TLS</a>
            <a class="nav-item nav-link" href="{$module_link}&action=manage_security&id={$zone->id}"><i class="fas fa-shield-alt mr-2"></i> Security</a>
            <a class="nav-item nav-link" href="{$module_link}&action=manage_speed&id={$zone->id}"><i class="fas fa-bolt mr-2"></i> Speed & Caching</a>
            <a class="nav-item nav-link active" href="{$module_link}&action=manage_ai&id={$zone->id}"><i class="fas fa-robot mr-2"></i> AI Crawl</a>
            <a class="nav-item nav-link" href="{$module_link}&action=manage_firewall&id={$zone->id}"><i class="fas fa-fire mr-2"></i> Firewall</a>
            <a class="nav-item nav-link return-link" href="{$module_link}"><i class="fas fa-arrow-left mr-2"></i> Dashboard</a>
        </div>
    </div>

    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h3 class="text-gradient mb-1">AI Crawl Control: {$zone->domain}</h3>
            <p class="text-muted small">Manage how AI bots and scrapers interact with your website.</p>
        </div>
    </div>

    {if $zone->status == 'Active'}
    {if $success == 'updated'}
        <div class="alert alert-glass alert-success"><i class="fas fa-check-circle mr-2"></i> AI Crawl settings updated successfully.</div>
    {/if}
    {if $error}
        <div class="alert alert-glass alert-danger"><i class="fas fa-exclamation-circle mr-2"></i> {$error}</div>
    {/if}

    <div class="card card-glass mb-4">
        <div class="card-body p-4">
            <div class="d-flex align-items-center">
                <div class="feature-icon-wrap ai mr-4"><i class="fas fa-robot"></i></div>
                <div class="flex-grow-1">
                    <h5 class="font-weight-bold mb-1" style="color: var(--text-main);">Block AI Crawlers</h5>
                    <p class="text-muted small mb-0">Challenge known AI bots to prevent them from crawling your content.</p>
                </div>
                <div class="ml-4">
                    <form method="post" action="{$module_link}&action=manage_ai&id={$zone->id}">
                        <input type="hidden" name="toggle_ai" value="true">
                        <input type="hidden" name="current_state" value="{$ai_mode}">
                        <div class="custom-control custom-switch emerald-switch-premium">
                            <input type="checkbox" class="custom-control-input" id="aiSwitch" {if $ai_mode == 'on'}checked{/if} onchange="this.form.submit()">
                            <label class="custom-control-label" for="aiSwitch"></label>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <div class="row">
        <div class="col-md-6 mb-3">
            <div class="status-card {if $ai_mode == 'on'}active-status{/if}">
                <div class="status-dot {if $ai_mode == 'on'}dot-active{else}dot-inactive{/if}"></div>
                <div>
                    <span class="status-label">Bot Fight Mode</span>
                    <span class="status-value">{if $ai_mode == 'on'}Enabled{else}Disabled{/if}</span>
                </div>
            </div>
        </div>
        <div class="col-md-6 mb-3">
            <div class="status-card">
                <div class="status-dot dot-info"></div>
                <div>
                    <span class="status-label">Protection Level</span>
                    <span class="status-value">{if $ai_mode == 'on'}Active Blocking{else}Passive Monitoring{/if}</span>
                </div>
            </div>
        </div>
    </div>

    <div class="info-banner mt-1">
        <i class="fas fa-shield-alt mr-2" style="color: var(--accent-color);"></i> Blocking AI crawlers helps protect your content from being used to train AI models.
    </div>
    {else}
    <!-- Domain Pending Message -->
    <div class="alert alert-glass alert-warning" style="border-left: 4px solid #f59e0b; background: rgba(245,158,11,0.06); padding: 30px; text-align: center;">
        <div style="font-size: 2.5rem; margin-bottom: 15px;"><i class="fas fa-clock" style="color: #f59e0b;"></i></div>
        <h4 style="color: var(--text-main); font-weight: 700; margin-bottom: 10px;">Domain Not Yet Active</h4>
        <p style="color: var(--text-muted); margin-bottom: 15px;">
            Your domain <strong>{$zone->domain}</strong> is still pending activation on Cloudflare.
            AI Crawl Control will become available once the domain is fully connected and active.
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
.cf-dns-container { --accent-color: {$accent_color}; --accent-glow: {$accent_color}33; --accent-soft: {$accent_color}1a; }
</style>
{literal}
<style>
.cf-dns-container.theme-dark { --bg-main:#000; --text-main:#e0e0e0; --text-muted:#888; --card-bg:rgba(255,255,255,0.05); --card-border:rgba(255,255,255,0.1); --row-hover:rgba(255,255,255,0.06); }
.cf-dns-container.theme-light { --bg-main:#f8fafc; --text-main:#0f172a; --text-muted:#64748b; --card-bg:#fff; --card-border:rgba(0,0,0,0.06); --row-hover:rgba(22,163,74,0.04); }
.cf-dns-container { font-family:'Inter',sans-serif; color:var(--text-main); }
.cf-dns-container .breadcrumb { display:none!important; }
.cf-dns-container .text-gradient { color:var(--accent-color)!important; font-weight:800; letter-spacing:-1px; }
.dns-nav-container { background:var(--card-bg); border:1px solid var(--card-border); border-radius:12px; padding:8px; backdrop-filter:blur(10px); }
.dns-nav .nav-link { color:var(--text-muted); border-radius:8px; padding:10px 15px; font-weight:500; transition:all .2s; font-size:.9rem; text-decoration:none; }
.dns-nav .nav-link:hover { color:var(--text-main); background:var(--row-hover); }
.dns-nav .nav-link.active { background:var(--accent-color); color:#fff!important; box-shadow:0 4px 12px var(--accent-soft); }
.dns-nav .nav-link.return-link { color:var(--text-muted); border-left:1px solid var(--card-border); border-radius:0 8px 8px 0; margin-left:10px; }
.dns-nav .nav-link.return-link:hover { color:#dc3545; background:rgba(220,53,69,.1); }
.cf-dns-container.theme-dark .dns-nav-container { background:rgba(255,255,255,.03); }
.alert-glass { border:none; border-radius:10px; padding:14px 20px; font-size:.9rem; font-weight:500; }
.alert-glass.alert-success { background:rgba(22,163,74,.08); color:var(--accent-color); border-left:4px solid var(--accent-color); }
.alert-glass.alert-danger { background:rgba(239,68,68,.08); color:#ef4444; border-left:4px solid #ef4444; }
.card-glass { background:var(--card-bg); backdrop-filter:blur(15px) saturate(180%); border:1px solid var(--card-border); border-radius:16px; box-shadow:0 8px 32px rgba(0,0,0,.06); }
.cf-dns-container.theme-dark .card-glass { box-shadow:0 8px 32px rgba(0,0,0,.4); }
.feature-icon-wrap { width:56px; height:56px; border-radius:16px; flex-shrink:0; display:flex; align-items:center; justify-content:center; font-size:1.3rem; }
.feature-icon-wrap.ai { background:rgba(124,58,237,.08); color:#7c3aed; }
.emerald-switch-premium { position:relative; display:inline-flex; align-items:center; padding-left:0!important; margin:0; }
.emerald-switch-premium .custom-control-input { display:none!important; }
.emerald-switch-premium .custom-control-label { position:relative; margin-bottom:0; cursor:pointer; width:52px; height:28px; padding-left:0!important; }
.emerald-switch-premium .custom-control-label::before,.emerald-switch-premium .custom-control-label::after { position:absolute!important; }
.emerald-switch-premium .custom-control-label::before { content:''!important; top:0!important; left:0!important; width:52px!important; height:28px!important; background-color:#cbd5e1!important; border:none!important; border-radius:100px!important; transition:all .3s ease!important; box-shadow:inset 0 2px 4px rgba(0,0,0,.05)!important; }
.cf-dns-container.theme-dark .emerald-switch-premium .custom-control-label::before { background-color:#334155!important; }
.emerald-switch-premium .custom-control-label::after { content:''!important; top:4px!important; left:4px!important; width:20px!important; height:20px!important; background-color:#fff!important; border-radius:50%!important; box-shadow:0 3px 6px rgba(0,0,0,.15)!important; transition:transform .3s cubic-bezier(.175,.885,.32,1.275)!important; border:none!important; transform:none!important; }
.emerald-switch-premium .custom-control-input:checked~.custom-control-label::before { background-color:var(--accent-color)!important; }
.emerald-switch-premium .custom-control-input:checked~.custom-control-label::after { transform:translateX(24px)!important; }
.status-card { background:var(--card-bg); border:1px solid var(--card-border); border-radius:16px; padding:20px 24px; display:flex; align-items:center; gap:16px; transition:all .3s; box-shadow:0 4px 20px rgba(0,0,0,.04); }
.status-card.active-status { border-color:var(--accent-color); background:var(--accent-soft); }
.status-dot { width:12px; height:12px; border-radius:50%; flex-shrink:0; }
.dot-active { background:var(--accent-color); box-shadow:0 0 10px var(--accent-glow); animation:pulse-dot 2s infinite; }
.dot-inactive { background:#94a3b8; }
.dot-info { background:#3b82f6; }
@keyframes pulse-dot { 0%,100%{ opacity:1 } 50%{ opacity:.5 } }
.status-label { display:block; font-size:.7rem; text-transform:uppercase; letter-spacing:1.5px; color:var(--text-muted); font-weight:600; }
.status-value { display:block; font-weight:700; font-size:1rem; color:var(--text-main); }
.info-banner { background:var(--card-bg); border:1px solid var(--card-border); border-radius:12px; padding:14px 20px; font-size:.85rem; color:var(--text-muted); }
</style>
{/literal}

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
