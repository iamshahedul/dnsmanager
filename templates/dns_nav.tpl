<div class="dns-nav-container mb-4">
    <div class="nav nav-pills nav-fill dns-nav" id="dns-tabs" role="tablist">
        <a class="nav-item nav-link {if $active_tab == 'dns'}active{/if}" href="{$module_link}&action=manage_dns&id={$zone->id}">
            <i class="fas fa-network-wired mr-2"></i> DNS Records
        </a>
        <a class="nav-item nav-link {if $active_tab == 'ssl'}active{/if}" href="{$module_link}&action=manage_ssl&id={$zone->id}">
            <i class="fas fa-lock mr-2"></i> SSL/TLS
        </a>
        <a class="nav-item nav-link {if $active_tab == 'security'}active{/if}" href="{$module_link}&action=manage_security&id={$zone->id}">
            <i class="fas fa-shield-alt mr-2"></i> Security
        </a>
        <a class="nav-item nav-link {if $active_tab == 'speed'}active{/if}" href="{$module_link}&action=manage_speed&id={$zone->id}">
            <i class="fas fa-bolt mr-2"></i> Speed & Caching
        </a>
        <a class="nav-item nav-link {if $active_tab == 'ai'}active{/if}" href="{$module_link}&action=manage_ai&id={$zone->id}">
            <i class="fas fa-robot mr-2"></i> AI Crawl
        </a>
        <a class="nav-item nav-link {if $active_tab == 'firewall'}active{/if}" href="{$module_link}&action=manage_firewall&id={$zone->id}">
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
