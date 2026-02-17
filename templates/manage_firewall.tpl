<style>.breadcrumb { display: none !important; }</style>
<div class="cf-dns-container theme-{$theme_mode}">
    <div class="dns-nav-container mb-4">
        <div class="nav nav-pills nav-fill dns-nav" id="dns-tabs" role="tablist">
            <a class="nav-item nav-link" href="{$module_link}&action=manage_dns&id={$zone->id}"><i class="fas fa-network-wired mr-2"></i> DNS Records</a>
            <a class="nav-item nav-link" href="{$module_link}&action=manage_ssl&id={$zone->id}"><i class="fas fa-lock mr-2"></i> SSL/TLS</a>
            <a class="nav-item nav-link" href="{$module_link}&action=manage_security&id={$zone->id}"><i class="fas fa-shield-alt mr-2"></i> Security</a>
            <a class="nav-item nav-link" href="{$module_link}&action=manage_speed&id={$zone->id}"><i class="fas fa-bolt mr-2"></i> Speed & Caching</a>
            <a class="nav-item nav-link" href="{$module_link}&action=manage_ai&id={$zone->id}"><i class="fas fa-robot mr-2"></i> AI Crawl</a>
            <a class="nav-item nav-link active" href="{$module_link}&action=manage_firewall&id={$zone->id}"><i class="fas fa-fire mr-2"></i> Firewall</a>
            <a class="nav-item nav-link return-link" href="{$module_link}"><i class="fas fa-arrow-left mr-2"></i> Dashboard</a>
        </div>
    </div>

    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h3 class="text-gradient mb-1">Firewall: {$zone->domain}</h3>
            <p class="text-muted small">Manage WAF custom rules and access control.</p>
        </div>
        {if $zone->status == 'Active'}
        <button class="btn btn-accent" data-toggle="modal" data-target="#addRuleModal">
            <i class="fas fa-plus mr-2"></i> Create Rule
        </button>
        {/if}
    </div>

    {if $zone->status == 'Active'}
    {if $success == 'rule_added'}
        <div class="alert alert-glass alert-success"><i class="fas fa-check-circle mr-2"></i> Firewall rule created successfully.</div>
    {elseif $success == 'rule_deleted'}
        <div class="alert alert-glass alert-success"><i class="fas fa-check-circle mr-2"></i> Firewall rule deleted successfully.</div>
    {/if}

    <div class="card card-glass">
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-custom mb-0">
                    <thead>
                        <tr>
                            <th class="px-4 py-3">Description</th>
                            <th class="py-3">Action</th>
                            <th class="py-3">Expression</th>
                            <th class="text-right px-4 py-3">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        {foreach from=$rules item=rule}
                        <tr class="rule-row">
                            <td class="px-4 py-3 align-middle font-weight-bold">{$rule.description}</td>
                            <td class="py-3 align-middle">
                                <span class="action-badge {if $rule.action == 'block'}badge-block{elseif $rule.action == 'challenge'}badge-challenge{elseif $rule.action == 'js_challenge'}badge-js{else}badge-allow{/if}">
                                    {$rule.action|ucfirst}
                                </span>
                            </td>
                            <td class="py-3 align-middle"><code class="expr-code">{$rule.filter.expression|truncate:60:"..."}</code></td>
                            <td class="px-4 py-3 align-middle text-right">
                                <form method="post" action="{$module_link}&action=manage_firewall&id={$zone->id}" onsubmit="return confirm('Delete this rule?');" style="display:inline">
                                    <input type="hidden" name="delete_rule" value="true">
                                    <input type="hidden" name="rule_id" value="{$rule.id}">
                                    <button type="submit" class="btn-icon-delete"><i class="fas fa-trash-alt"></i></button>
                                </form>
                            </td>
                        </tr>
                        {foreachelse}
                        <tr>
                            <td colspan="4" class="text-center py-5">
                                <i class="fas fa-shield-alt fa-3x mb-3" style="color:var(--card-border);"></i>
                                <p class="text-muted mb-1">No custom firewall rules found.</p>
                            </td>
                        </tr>
                        {/foreach}
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<!-- Add Rule Modal -->
<div class="modal fade" id="addRuleModal" tabindex="-1" role="dialog">
    <div class="modal-dialog modal-dialog-centered" role="document">
        <div class="modal-content dns-premium-modal">
            <div class="modal-header-custom">
                <h5 class="modal-title-custom">Create Firewall Rule</h5>
                <button type="button" class="close-btn" data-dismiss="modal"><i class="fas fa-times"></i></button>
            </div>
            <form method="post" action="{$module_link}&action=manage_firewall&id={$zone->id}">
                <input type="hidden" name="add_rule" value="true">
                <div class="modal-body p-4">
                    <div class="form-group-custom mb-3">
                        <label class="form-label-custom">Rule Name</label>
                        <input type="text" name="description" class="form-input-custom" required placeholder="e.g. Block Bad Bot">
                    </div>
                    <div class="form-group-custom mb-3">
                        <label class="form-label-custom">Action</label>
                        <select name="rule_action" class="form-input-custom">
                            <option value="block">Block</option>
                            <option value="js_challenge">JS Challenge</option>
                            <option value="challenge">Managed Challenge</option>
                            <option value="allow">Allow</option>
                        </select>
                    </div>
                    <div class="form-group-custom mb-3">
                        <label class="form-label-custom">Expression (Filter)</label>
                        <textarea name="expression" class="form-input-custom" style="height:100px;padding-top:10px;" required placeholder="(ip.src eq 1.2.3.4)"></textarea>
                        <small class="text-muted mt-2 d-block">Use Cloudflare filter syntax.</small>
                    </div>
                </div>
                <div class="modal-footer-custom">
                    <button type="button" class="btn btn-cancel" data-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-save">Create Rule</button>
                </div>
            </form>
        </div>
    </div>
</div>
    {else}
    <!-- Domain Pending Message -->
    <div class="alert alert-glass alert-warning" style="border-left: 4px solid #f59e0b; background: rgba(245,158,11,0.06); padding: 30px; text-align: center;">
        <div style="font-size: 2.5rem; margin-bottom: 15px;"><i class="fas fa-clock" style="color: #f59e0b;"></i></div>
        <h4 style="color: var(--text-main); font-weight: 700; margin-bottom: 10px;">Domain Not Yet Active</h4>
        <p style="color: var(--text-muted); margin-bottom: 15px;">
            Your domain <strong>{$zone->domain}</strong> is still pending activation on Cloudflare.
            Firewall rules will become available once the domain is fully connected and active.
        </p>
        <p style="color: var(--text-muted); font-size: 0.85rem;">
            <i class="fas fa-info-circle mr-1"></i> Please update your domain's nameservers to Cloudflare's nameservers and wait for propagation.
        </p>
        <a href="{$module_link}&action=manage_dns&id={$zone->id}" class="btn btn-sm" style="background: var(--accent-color); color: #fff; border-radius: 8px; padding: 8px 20px; margin-top: 10px;">
            <i class="fas fa-arrow-left mr-2"></i> Back to DNS Records
        </a>
    </div>
</div>
    {/if}

<style>
@import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&display=swap');
.cf-dns-container { --accent-color: {$accent_color}; --accent-glow: {$accent_color}33; --accent-soft: {$accent_color}1a; }
.cf-dns-container.theme-dark { --bg-main:#000; --text-main:#e0e0e0; --text-muted:#888; --card-bg:rgba(255,255,255,0.05); --card-border:rgba(255,255,255,0.1); --row-hover:rgba(255,255,255,0.06); --input-bg:rgba(0,0,0,0.2); }
.cf-dns-container.theme-light { --bg-main:#f8fafc; --text-main:#0f172a; --text-muted:#64748b; --card-bg:#fff; --card-border:rgba(0,0,0,0.06); --row-hover:rgba(22,163,74,0.04); --input-bg:#f1f5f9; }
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
.card-glass { background:var(--card-bg); backdrop-filter:blur(15px) saturate(180%); border:1px solid var(--card-border); border-radius:16px; box-shadow:0 8px 32px rgba(0,0,0,.06); overflow:hidden; }
.cf-dns-container.theme-dark .card-glass { box-shadow:0 8px 32px rgba(0,0,0,.4); }
.btn-accent { background:var(--accent-color); color:#fff!important; border:none; font-weight:600; border-radius:10px; padding:10px 20px; box-shadow:0 6px 20px var(--accent-glow); transition:all .2s; }
.btn-accent:hover { transform:translateY(-2px); box-shadow:0 10px 30px var(--accent-glow); opacity:.95; }
.table-custom { margin:0; }
.table-custom thead th { border:none; font-size:.7rem; text-transform:uppercase; letter-spacing:1.5px; color:var(--text-muted); font-weight:600; background:var(--row-hover); }
.table-custom tbody td { border-top:1px solid var(--card-border); color:var(--text-main); font-size:.9rem; }
.rule-row { transition:background .2s; }
.rule-row:hover { background:var(--row-hover); }
.action-badge { padding:5px 12px; border-radius:8px; font-size:.75rem; font-weight:600; display:inline-block; }
.badge-block { background:rgba(239,68,68,.08); color:#ef4444; }
.badge-challenge { background:rgba(245,158,11,.08); color:#f59e0b; }
.badge-js { background:rgba(59,130,246,.08); color:#3b82f6; }
.badge-allow { background:rgba(22,163,74,.08); color:var(--accent-color); }
.expr-code { background:var(--row-hover); color:var(--text-muted); padding:4px 10px; border-radius:6px; font-size:.8rem; }
.btn-icon-delete { background:none; border:none; color:#94a3b8; padding:8px 12px; border-radius:8px; cursor:pointer; transition:all .2s; }
.btn-icon-delete:hover { color:#ef4444; background:rgba(239,68,68,.08); }
/* Modal */
.dns-premium-modal { background:var(--card-bg); border:1px solid var(--card-border); border-radius:20px; box-shadow:0 25px 50px rgba(0,0,0,.2); }
.modal-header-custom { display:flex; justify-content:space-between; align-items:center; padding:24px 30px 0; }
.modal-title-custom { font-weight:700; font-size:1.2rem; color:var(--text-main); }
.close-btn { background:none; border:none; color:var(--text-muted); font-size:1.1rem; cursor:pointer; padding:8px; border-radius:8px; transition:all .2s; }
.close-btn:hover { background:var(--row-hover); color:var(--text-main); }
.form-label-custom { display:block; font-weight:600; font-size:.85rem; color:var(--text-main); margin-bottom:6px; }
.form-input-custom { width:100%; background:var(--input-bg); border:1px solid var(--card-border); color:var(--text-main); border-radius:10px; padding:10px 14px; font-size:.9rem; transition:border-color .2s; }
.form-input-custom:focus { outline:none; border-color:var(--accent-color); box-shadow:0 0 0 3px var(--accent-soft); }
.modal-footer-custom { padding:10px 30px 24px; display:flex; gap:12px; }
.btn-cancel { flex:1; height:44px; border-radius:10px; background:var(--row-hover); border:none; color:var(--text-muted); font-weight:600; transition:all .2s; }
.btn-save { flex:2; height:44px; border-radius:10px; background:var(--accent-color); border:none; color:#fff!important; font-weight:600; box-shadow:0 8px 20px var(--accent-soft); transition:all .2s; }
.btn-save:hover { transform:translateY(-2px); box-shadow:0 12px 30px var(--accent-soft); }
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
