<%@ Page Language="C#" AutoEventWireup="true" CodeFile="RMultiWinDHTMLX.aspx.cs" Inherits="MegaMenu" %>

<!DOCTYPE html>
<html lang="en">
<head id="Head1" runat="server">
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Rafai Webtrans</title>
    <link href="https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@400;500;600;700;800&family=DM+Sans:wght@300;400;500;600&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet" />
    <style>
        *, *::before, *::after {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        :root {
            /* Brand */
            --brand: #006DB7;
            --brand-dark: #005a99;
            --brand-darker: #004578;
            --brand-light: #2585cc;
            --brand-pale: #d0eaf8;
            --brand-ultra: #eaf4fc;
            --brand-glow: rgba(0,109,183,.18);
            /* Topbar — solid brand blue */
            --nav-h: 54px;
            --nav-bg: #006DB7;
            --nav-border: #0060a3;
            --nav-text: rgba(255,255,255,.88);
            --nav-text-hover: #ffffff;
            --nav-muted: rgba(255,255,255,.55);
            --nav-chip-bg: rgba(0,0,0,.14);
            --nav-chip-bdr: rgba(255,255,255,.22);
            --nav-divider: rgba(255,255,255,.2);
            /* Content / mega — light */
            --bg: #f2f7fc;
            --surface: #ffffff;
            --surface-raised: #ffffff;
            --mega-bg: #ffffff;
            --mega-border: #d8eaf6;
            --mega-shadow: 0 8px 40px rgba(0,60,120,.12), 0 2px 8px rgba(0,60,120,.07);
            /* Text */
            --text-dark: #0d1f30;
            --text-body: #2c4a62;
            --text-muted: #6a93b0;
            --text-dim: #9bbdd4;
            /* Tab bar */
            --tab-bg: #f8fbfe;
            --tab-border: #d8eaf6;
            --tab-active-bg: #ffffff;
            /* Misc */
            --border: #d8eaf6;
            --radius: 7px;
            --transition: .17s cubic-bezier(.4,0,.2,1);
        }

        html, body {
            height: 100%;
            overflow: hidden;
            background: var(--bg);
            color: var(--text-body);
            font-family: 'DM Sans', sans-serif;
        }

        /* ══════════════════ TOPBAR ══════════════════ */
        #topnav {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            height: var(--nav-h);
            background: var(--nav-bg);
            border-bottom: 1px solid var(--nav-border);
            display: flex;
            align-items: center;
            z-index: 500;
            box-shadow: 0 2px 12px rgba(0,60,120,.22);
        }

        /* Logo */
        #logo-zone {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 0 18px 0 16px;
            height: 100%;
            border-right: 1px solid var(--nav-divider);
            text-decoration: none;
            flex-shrink: 0;
            cursor: pointer;
            transition: background var(--transition);
        }

            #logo-zone:hover {
                background: rgba(0,0,0,.12);
            }

        .logo-mark {
            width: 32px;
            height: 32px;
            flex-shrink: 0;
            background: rgba(255,255,255,.18);
            border: 1px solid rgba(255,255,255,.3);
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

            .logo-mark svg {
                width: 18px;
                height: 18px;
                color: #fff;
            }

        .logo-text {
            display: flex;
            flex-direction: column;
            line-height: 1;
        }

        .logo-main {
            font-family: 'Barlow Condensed', sans-serif;
            font-size: 17px;
            font-weight: 800;
            color: #fff;
            letter-spacing: .1em;
        }

        .logo-sub {
            font-family: 'JetBrains Mono', monospace;
            font-size: 8px;
            color: rgba(255,255,255,.65);
            letter-spacing: .14em;
            text-transform: uppercase;
            margin-top: 2px;
        }

        /* Nav items */
        #nav-menu {
            display: flex;
            align-items: stretch;
            height: 100%;
            padding: 0 2px;
        }

        .nav-item {
            position: relative;
            display: flex;
            align-items: center;
        }

        .nav-trigger {
            display: flex;
            align-items: center;
            gap: 5px;
            padding: 0 15px;
            height: 100%;
            font-family: 'Barlow Condensed', sans-serif;
            font-size: 14px;
            font-weight: 600;
            letter-spacing: .07em;
            text-transform: uppercase;
            color: var(--nav-text);
            cursor: pointer;
            white-space: nowrap;
            border-bottom: 3px solid transparent;
            transition: background var(--transition), color var(--transition), border-color var(--transition);
            user-select: none;
        }

            .nav-trigger:hover,
            .nav-item.open > .nav-trigger {
                color: var(--nav-text-hover);
                background: rgba(0,0,0,.15);
                border-bottom-color: rgba(255,255,255,.7);
            }

        .nav-arrow {
            width: 11px;
            height: 11px;
            flex-shrink: 0;
            color: rgba(255,255,255,.5);
            transition: transform var(--transition), color var(--transition);
        }

        .nav-trigger:hover .nav-arrow {
            color: rgba(255,255,255,.9);
        }

        .nav-item.open > .nav-trigger .nav-arrow {
            transform: rotate(180deg);
            color: #fff;
        }

        /* Search trigger */
        #search-trigger {
            display: flex;
            align-items: center;
            gap: 7px;
            padding: 6px 12px;
            margin: 0 4px;
            background: rgba(255,255,255,.1);
            border: 1px solid rgba(255,255,255,.2);
            border-radius: 20px;
            cursor: pointer;
            color: rgba(255,255,255,.8);
            font-family: 'DM Sans', sans-serif;
            font-size: 12px;
            transition: background var(--transition), color var(--transition);
            white-space: nowrap;
            flex-shrink: 0;
        }

            #search-trigger:hover {
                background: rgba(255,255,255,.2);
                color: #fff;
            }

            #search-trigger svg {
                width: 13px;
                height: 13px;
                flex-shrink: 0;
            }

        .search-kbd {
            font-family: 'JetBrains Mono', monospace;
            font-size: 9px;
            background: rgba(0,0,0,.15);
            border-radius: 3px;
            padding: 1px 5px;
            color: rgba(255,255,255,.7);
        }

        /* Right zone */
        #nav-right {
            display: flex;
            align-items: center;
            gap: 5px;
            padding: 0 12px;
            margin-left: auto;
            flex-shrink: 0;
            border-left: 1px solid var(--nav-divider);
            height: 100%;
        }

        .tb-chip {
            display: flex;
            align-items: center;
            gap: 5px;
            background: var(--nav-chip-bg);
            border: 1px solid var(--nav-chip-bdr);
            border-radius: 20px;
            padding: 4px 11px 4px 8px;
            white-space: nowrap;
            flex-shrink: 0;
            cursor: pointer;
            transition: background var(--transition), border-color var(--transition);
        }

            .tb-chip:hover {
                background: rgba(0,0,0,.22);
                border-color: rgba(255,255,255,.35);
            }

            .tb-chip .ci {
                display: flex;
                align-items: center;
                color: rgba(255,255,255,.6);
            }

                .tb-chip .ci svg {
                    width: 12px;
                    height: 12px;
                }

            .tb-chip .cl {
                font-size: 9px;
                font-weight: 700;
                color: rgba(255,255,255,.45);
                text-transform: uppercase;
                letter-spacing: .1em;
            }

            .tb-chip .cv {
                font-size: 12px;
                font-weight: 600;
                color: #fff;
            }

            .tb-chip a.cv {
                color: #fff;
                text-decoration: none;
            }

        .chip-track {
            background: rgba(255,255,255,.12);
            border-color: rgba(255,255,255,.3);
        }

        .nav-divider {
            width: 1px;
            height: 20px;
            background: var(--nav-divider);
            flex-shrink: 0;
        }

        #topnav-clock {
            font-family: 'JetBrains Mono', monospace;
            font-size: 11px;
            color: rgba(255,255,255,.5);
            white-space: nowrap;
            flex-shrink: 0;
            letter-spacing: .04em;
        }

        #logout-btn {
            display: flex;
            align-items: center;
            gap: 6px;
            background: rgba(255,255,255,.1);
            border: 1px solid rgba(255,255,255,.22);
            border-radius: 6px;
            padding: 5px 11px;
            color: rgba(255,255,255,.85);
            font-size: 12px;
            font-weight: 500;
            text-decoration: none;
            cursor: pointer;
            flex-shrink: 0;
            white-space: nowrap;
            transition: background var(--transition), border-color var(--transition), color var(--transition);
        }

            #logout-btn:hover {
                background: rgba(220,50,50,.35);
                border-color: rgba(255,120,120,.45);
                color: #fff;
            }

            #logout-btn svg {
                width: 13px;
                height: 13px;
            }

        /* ══════════════════ MEGA PANEL ══════════════════ */
        .mega-panel {
            position: fixed;
            top: var(--nav-h);
            left: 0;
            right: 0;
            background: var(--mega-bg);
            border-bottom: 2px solid var(--brand-pale);
            box-shadow: var(--mega-shadow);
            z-index: 490;
            display: none;
            /* SCROLL FIX: cap height so all content is reachable */
            max-height: calc(100vh - var(--nav-h));
            overflow-y: auto;
            animation: megaIn .15s cubic-bezier(.4,0,.2,1);
        }

            .mega-panel.visible {
                display: block;
            }

        @keyframes megaIn {
            from {
                opacity: 0;
                transform: translateY(-6px);
            }

            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        /* Blue accent stripe at top of panel */
        .mega-panel::before {
            content: '';
            display: block;
            height: 3px;
            background: linear-gradient(90deg, var(--brand), var(--brand-light));
        }

        .mega-inner {
            max-width: 1440px;
            margin: 0 auto;
            display: flex;
            gap: 0;
            padding: 0 32px;
            align-items: flex-start; /* KEY: don't stretch columns */
        }

        /* column */
        .mega-group {
            flex: 1;
            min-width: 0;
            padding: 20px 20px 20px;
            border-right: 1px solid var(--border);
            /* SCROLL FIX: each column independently scrollable */
            max-height: calc(100vh - var(--nav-h) - 6px);
            overflow-y: auto;
        }

            .mega-group::-webkit-scrollbar {
                width: 3px;
            }

            .mega-group::-webkit-scrollbar-thumb {
                background: var(--brand-pale);
                border-radius: 4px;
            }

            .mega-group:last-child {
                border-right: none;
            }

        .mega-group-title {
            font-family: 'Barlow Condensed', sans-serif;
            font-size: 11px;
            font-weight: 700;
            letter-spacing: .15em;
            text-transform: uppercase;
            color: var(--brand);
            margin-bottom: 10px;
            padding-bottom: 8px;
            border-bottom: 2px solid var(--brand-pale);
            display: flex;
            align-items: center;
            gap: 6px;
            position: sticky;
            top: 0;
            background: var(--mega-bg);
            z-index: 1;
            padding-top: 2px;
        }

            .mega-group-title svg {
                width: 12px;
                height: 12px;
                color: var(--brand-light);
            }

        .mega-link {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 6px 8px;
            border-radius: 5px;
            color: var(--text-body);
            font-size: 13px;
            cursor: pointer;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            transition: background var(--transition), color var(--transition), padding-left var(--transition);
            margin: 1px 0;
        }

            .mega-link:hover {
                background: var(--brand-ultra);
                color: var(--brand);
                padding-left: 13px;
            }

            .mega-link .ml-dot {
                width: 5px;
                height: 5px;
                border-radius: 50%;
                background: var(--brand-light);
                flex-shrink: 0;
                opacity: .35;
                transition: opacity var(--transition);
            }

            .mega-link:hover .ml-dot {
                opacity: 1;
            }

        .mega-subgroup {
            margin-top: 12px;
        }

        .mega-subgroup-title {
            font-size: 9.5px;
            font-weight: 700;
            letter-spacing: .13em;
            text-transform: uppercase;
            color: var(--text-dim);
            margin-bottom: 5px;
            padding-left: 8px;
        }

        /* backdrop */
        #mega-backdrop {
            position: fixed;
            inset: 0;
            top: var(--nav-h);
            z-index: 480;
            display: none;
        }

            #mega-backdrop.visible {
                display: block;
            }

        /* ══════════════════ CONTENT / TABS ══════════════════ */
        #main {
            position: fixed;
            top: var(--nav-h);
            left: 0;
            right: 0;
            bottom: 0;
            display: flex;
            flex-direction: column;
        }

        #tab-bar {
            display: flex;
            align-items: center;
            background: var(--tab-bg);
            border-bottom: 1px solid var(--tab-border);
            overflow-x: auto;
            overflow-y: hidden;
            flex-shrink: 0;
            min-height: 36px;
        }

            #tab-bar::-webkit-scrollbar {
                height: 2px;
            }

            #tab-bar::-webkit-scrollbar-thumb {
                background: var(--brand-pale);
            }

        .tab {
            display: flex;
            align-items: center;
            gap: 6px;
            padding: 0 14px;
            height: 36px;
            font-size: 12px;
            color: var(--text-muted);
            white-space: nowrap;
            cursor: pointer;
            border-right: 1px solid var(--tab-border);
            border-bottom: 2px solid transparent;
            transition: color var(--transition), border-color var(--transition), background var(--transition);
            flex-shrink: 0;
            user-select: none;
        }

            .tab:hover {
                color: var(--text-body);
                background: #edf4fb;
            }

            .tab.active {
                color: var(--brand);
                border-bottom-color: var(--brand);
                background: var(--tab-active-bg);
                font-weight: 500;
            }

        .tab-x {
            width: 14px;
            height: 14px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--text-dim);
            transition: background var(--transition), color var(--transition);
        }

            .tab-x:hover {
                background: rgba(0,109,183,.12);
                color: var(--brand);
            }

            .tab-x svg {
                width: 10px;
                height: 10px;
            }

        #frames {
            flex: 1;
            position: relative;
            overflow: hidden;
        }

        .frame-pane {
            position: absolute;
            inset: 0;
            display: none;
        }

            .frame-pane.active {
                display: flex;
                flex-direction: column;
            }

            .frame-pane iframe {
                flex: 1;
                width: 100%;
                height: 100%;
                border: none;
                background: #fff;
            }

        /* ══════════════════ HOME SCREEN ══════════════════ */
        #home-screen {
            position: absolute;
            inset: 0;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            overflow: hidden;
            background: linear-gradient(155deg, #eaf4fc 0%, #f6faff 40%, #e8f2fb 100%);
        }

            /* subtle grid */
            #home-screen::before {
                content: '';
                position: absolute;
                inset: 0;
                background-image: linear-gradient(rgba(0,109,183,.05) 1px, transparent 1px), linear-gradient(90deg, rgba(0,109,183,.05) 1px, transparent 1px);
                background-size: 44px 44px;
                pointer-events: none;
            }

        /* SVG route bg */
        #home-bg {
            position: absolute;
            inset: 0;
            pointer-events: none;
            overflow: hidden;
        }

        #route-svg {
            width: 100%;
            height: 100%;
            opacity: .35;
        }

        /* radial spot */
        #home-screen::after {
            content: '';
            position: absolute;
            inset: 0;
            background: radial-gradient(ellipse 60% 55% at 50% 50%, rgba(0,109,183,.07) 0%, transparent 70%);
            pointer-events: none;
        }

        .home-center {
            position: relative;
            z-index: 2;
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 16px;
            text-align: center;
        }

        .home-logo-ring {
            width: 84px;
            height: 84px;
            border-radius: 22px;
            background: linear-gradient(135deg, var(--brand-darker), var(--brand));
            display: flex;
            align-items: center;
            justify-content: center;
            box-shadow: 0 8px 32px var(--brand-glow), 0 0 0 6px rgba(0,109,183,.08), inset 0 1px 0 rgba(255,255,255,.2);
            animation: logo-breathe 4s ease-in-out infinite;
        }

        @keyframes logo-breathe {
            0%,100% {
                box-shadow: 0 8px 32px var(--brand-glow), 0 0 0 6px rgba(0,109,183,.08), inset 0 1px 0 rgba(255,255,255,.2);
            }

            50% {
                box-shadow: 0 12px 48px rgba(0,109,183,.3), 0 0 0 10px rgba(0,109,183,.06), inset 0 1px 0 rgba(255,255,255,.2);
            }
        }

        .home-logo-ring svg {
            width: 42px;
            height: 42px;
            color: #fff;
        }

        .home-title {
            font-family: 'Barlow Condensed', sans-serif;
            font-size: 40px;
            font-weight: 800;
            color: var(--text-dark);
            letter-spacing: .05em;
            line-height: 1;
        }

            .home-title span {
                color: var(--brand);
            }

        .home-sub {
            font-family: 'JetBrains Mono', monospace;
            font-size: 10.5px;
            letter-spacing: .18em;
            color: var(--brand-light);
            text-transform: uppercase;
        }

        .home-desc {
            font-size: 14px;
            color: var(--text-muted);
            max-width: 360px;
            line-height: 1.75;
        }

        /* stats */
        .home-stats {
            display: flex;
            gap: 1px;
            border-radius: 10px;
            overflow: hidden;
            border: 1px solid var(--border);
            box-shadow: 0 2px 12px rgba(0,60,120,.07);
            margin-top: 6px;
        }

        .stat-cell {
            background: var(--surface);
            padding: 12px 26px;
            text-align: center;
            flex: 1;
        }

        .stat-num {
            font-family: 'Barlow Condensed', sans-serif;
            font-size: 26px;
            font-weight: 700;
            color: var(--brand);
            line-height: 1;
        }

        .stat-lbl {
            font-size: 10px;
            color: var(--text-dim);
            text-transform: uppercase;
            letter-spacing: .1em;
            margin-top: 3px;
        }

        /* quick links */
        .home-quicklinks {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
            justify-content: center;
            margin-top: 4px;
        }

        .ql-btn {
            display: flex;
            align-items: center;
            gap: 7px;
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 8px;
            padding: 8px 14px;
            font-size: 12px;
            font-weight: 500;
            color: var(--text-body);
            cursor: pointer;
            transition: background var(--transition), border-color var(--transition), color var(--transition);
        }

            .ql-btn:hover {
                background: var(--brand-ultra);
                border-color: var(--brand-pale);
                color: var(--brand);
            }

            .ql-btn svg {
                width: 13px;
                height: 13px;
                color: var(--brand-light);
            }

        /* shortcut pills */
        .home-keys {
            display: flex;
            gap: 7px;
            flex-wrap: wrap;
            justify-content: center;
        }

        .key-pill {
            display: flex;
            align-items: center;
            gap: 5px;
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 20px;
            padding: 4px 11px;
            font-size: 11px;
            color: var(--text-muted);
        }

        .key-badge {
            background: var(--bg);
            border: 1px solid var(--border);
            border-radius: 3px;
            padding: 1px 5px;
            font-family: 'JetBrains Mono', monospace;
            font-size: 10px;
            color: var(--brand);
        }

        /* load bar */
        #load-bar {
            position: fixed;
            top: var(--nav-h);
            left: 0;
            height: 2px;
            width: 0;
            background: linear-gradient(90deg, var(--brand), var(--brand-light));
            transition: width .4s, opacity .3s;
            z-index: 600;
            border-radius: 0 2px 2px 0;
            box-shadow: 0 0 8px rgba(0,109,183,.4);
        }

        /* ══════════════════ SEARCH OVERLAY ══════════════════ */
        #search-overlay {
            position: fixed;
            inset: 0;
            top: var(--nav-h);
            background: rgba(15,30,50,.45);
            backdrop-filter: blur(6px);
            -webkit-backdrop-filter: blur(6px);
            z-index: 600;
            display: none;
            align-items: flex-start;
            justify-content: center;
            padding-top: 48px;
        }

            #search-overlay.open {
                display: flex;
            }

        #search-box-wrap {
            width: 100%;
            max-width: 640px;
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 20px 60px rgba(0,50,100,.18), 0 4px 16px rgba(0,50,100,.1);
            animation: megaIn .15s ease;
        }

        #search-input-row {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 14px 18px;
            border-bottom: 1px solid var(--border);
        }

            #search-input-row svg {
                width: 18px;
                height: 18px;
                color: var(--brand);
                flex-shrink: 0;
            }

        #search-inp {
            flex: 1;
            background: none;
            border: none;
            outline: none;
            color: var(--text-dark);
            font-family: 'DM Sans', sans-serif;
            font-size: 16px;
        }

            #search-inp::placeholder {
                color: var(--text-dim);
            }

        #search-close-btn {
            background: none;
            border: none;
            cursor: pointer;
            color: var(--text-muted);
            padding: 4px;
            border-radius: 4px;
            transition: color var(--transition);
        }

            #search-close-btn:hover {
                color: var(--text-dark);
            }

            #search-close-btn svg {
                width: 15px;
                height: 15px;
            }

        #search-results {
            max-height: 420px;
            overflow-y: auto;
            padding: 6px 0;
        }

            #search-results::-webkit-scrollbar {
                width: 3px;
            }

            #search-results::-webkit-scrollbar-thumb {
                background: var(--border);
            }

        .sr-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 9px 18px;
            cursor: pointer;
            transition: background var(--transition);
        }

            .sr-item:hover {
                background: var(--brand-ultra);
            }

        .sri-icon {
            width: 30px;
            height: 30px;
            background: var(--brand-ultra);
            border: 1px solid var(--brand-pale);
            border-radius: 7px;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }

            .sri-icon svg {
                width: 14px;
                height: 14px;
                color: var(--brand);
            }

        .sri-text {
            flex: 1;
            min-width: 0;
        }

        .sri-name {
            font-size: 13px;
            color: var(--text-dark);
            font-weight: 500;
        }

        .sri-path {
            font-size: 11px;
            color: var(--text-muted);
            margin-top: 1px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }

        .hl {
            color: var(--brand);
            background: var(--brand-ultra);
            border-radius: 2px;
            padding: 0 1px;
            font-weight: 600;
        }

        #search-empty {
            padding: 32px 20px;
            text-align: center;
            font-size: 13px;
            color: var(--text-muted);
            display: none;
        }

        #search-hint {
            padding: 14px 18px 16px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .sh-label {
            font-size: 11px;
            color: var(--text-dim);
            text-transform: uppercase;
            letter-spacing: .1em;
        }

        /* responsive */
        @media (max-width: 860px) {
            .tb-chip .cl {
                display: none;
            }

            #topnav-clock {
                display: none;
            }
        }

        @media (max-width: 640px) {
            .tb-chip {
                display: none;
            }
        }
    </style>
</head>
<body>

    <div id="load-bar"></div>

    <!-- ══════════════ TOPNAV ══════════════ -->
    <nav id="topnav">

        <!-- Logo / Home -->
        <a id="logo-zone" href="#" onclick="portalShowHome(); return false;" title="Home">
            <div class="logo-mark">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                    <rect x="1" y="3" width="15" height="13" rx="1" />
                    <path d="M16 8h4l3 4v4h-7V8z" />
                    <circle cx="5.5" cy="18.5" r="2.5" />
                    <circle cx="18.5" cy="18.5" r="2.5" />
                </svg>
            </div>
            <div class="logo-text">
                <span class="logo-main">SNGT</span>
                <span class="logo-sub">Transport&nbsp;Management</span>
            </div>
        </a>

        <!-- Mega nav (built by JS) -->
        <div id="nav-menu"></div>

        <!-- Search -->
        <button id="search-trigger" title="Search (Ctrl+F)">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <circle cx="11" cy="11" r="8" />
                <line x1="21" y1="21" x2="16.65" y2="16.65" />
            </svg>
            Search
       
            <span class="search-kbd">Ctrl+F</span>
        </button>

        <!-- Right zone -->
        <div id="nav-right">

            <!-- Department chip — onclick opens in tab via portalOpenTab() -->
            <div class="tb-chip" id="Div1" title="Change Department">
                <span class="ci">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z" />
                        <polyline points="9 22 9 12 15 12 15 22" />
                    </svg></span>
                <span class="cl">Dept</span>
                <%--<asp:Label ID="lblDept" runat="server" CssClass="cv" Text="—" />--%>
                <asp:HyperLink ID="lblDept" runat="server" CssClass="cv" NavigateUrl="frmBranchCategory.aspx" Text="—" />

            </div>

            <div class="nav-divider"></div>
            <!-- Branch chip — onclick opens in tab via portalOpenTab() -->
            <div class="tb-chip" id="chip-branch" title="Change Branch">

                <span class="ci">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z" />
                        <polyline points="9 22 9 12 15 12 15 22" />
                    </svg></span>
                <span class="cl">Branch</span>
                <%--<asp:Label ID="lblBranch" runat="server" CssClass="cv" Text="—" />--%>
                <asp:HyperLink ID="lblBranch" runat="server" CssClass="cv" NavigateUrl="frmBranchCategory.aspx" Text="—" />
            </div>


            <div class="nav-divider"></div>

            <!-- Year chip -->
            <div class="tb-chip" id="chip-year" title="Change Financial Year">

                <span class="ci">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="3" y="4" width="18" height="18" rx="2" />
                        <line x1="16" y1="2" x2="16" y2="6" />
                        <line x1="8" y1="2" x2="8" y2="6" />
                        <line x1="3" y1="10" x2="21" y2="10" />
                    </svg></span>
                <span class="cl">Year</span>
                <%--<asp:Label ID="lblYear" runat="server" CssClass="cv" Text="—" />--%>
                <asp:HyperLink ID="lblYear" runat="server" CssClass="cv" NavigateUrl="frmBranchCategory.aspx" Text="—" />

            </div>

            <div class="nav-divider"></div>

            <!-- Tracking chip -->
            <div class="tb-chip chip-track" id="chip-tracking" title="Open Tracking">
                <span class="ci">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="12" r="10" />
                        <polygon points="16.24 7.76 14.12 14.12 7.76 16.24 9.88 9.88 16.24 7.76" />
                    </svg></span>
                <span class="cl">Quick</span>
                <span class="cv">Tracking</span>
            </div>

            <div class="nav-divider"></div>
            <span id="topnav-clock"></span>
            <div class="nav-divider"></div>

            <button id="logout-btn" onclick="Logout(); return false;">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4" />
                    <polyline points="16 17 21 12 16 7" />
                    <line x1="21" y1="12" x2="9" y2="12" />
                </svg>
                Logout
            </button>
        </div>

    </nav>

    <!-- Mega panels & backdrop (built by JS) -->
    <div id="mega-panels"></div>
    <div id="mega-backdrop"></div>

    <!-- ══════════════ MAIN ══════════════ -->
    <div id="main">
        <div id="tab-bar"></div>
        <div id="frames">

            <!-- HOME SCREEN -->
            <div id="home-screen">
                <div id="home-bg">
                    <svg id="route-svg" viewBox="0 0 1400 700" preserveAspectRatio="xMidYMid slice" xmlns="http://www.w3.org/2000/svg">
                        <g stroke="#006DB7" fill="none" stroke-width="1.2">
                            <path d="M0,350 Q200,200 400,280 T800,240 T1200,300 T1400,200" stroke-dasharray="7 4" opacity=".7" />
                            <path d="M0,180 Q300,350 600,280 T1100,320 T1400,180" stroke-dasharray="5 5" opacity=".5" />
                            <path d="M100,700 Q400,500 700,420 T1300,460" stroke-dasharray="6 4" opacity=".6" />
                            <path d="M0,500 Q350,400 650,480 T1400,380" stroke-dasharray="4 6" opacity=".4" />
                            <line x1="140" y1="260" x2="520" y2="380" opacity=".5" />
                            <line x1="520" y1="380" x2="820" y2="240" opacity=".5" />
                            <line x1="820" y1="240" x2="1100" y2="320" opacity=".5" />
                            <line x1="1100" y1="320" x2="1300" y2="200" opacity=".5" />
                            <line x1="300" y1="480" x2="640" y2="350" opacity=".4" />
                            <line x1="640" y1="350" x2="950" y2="450" opacity=".4" />
                            <line x1="950" y1="450" x2="1250" y2="380" opacity=".4" />
                        </g>
                        <g fill="#006DB7" opacity=".6">
                            <circle cx="140" cy="260" r="6" />
                            <circle cx="520" cy="380" r="6" />
                            <circle cx="820" cy="240" r="6" />
                            <circle cx="1100" cy="320" r="6" />
                            <circle cx="1300" cy="200" r="5" />
                            <circle cx="300" cy="480" r="5" />
                            <circle cx="640" cy="350" r="5" />
                            <circle cx="950" cy="450" r="5" />
                            <circle cx="1250" cy="380" r="5" />
                        </g>
                        <g fill="none" stroke="#006DB7" opacity=".25">
                            <circle cx="140" cy="260" r="14" />
                            <circle cx="820" cy="240" r="14" />
                            <circle cx="1100" cy="320" r="14" />
                        </g>
                        <!-- animated dots -->
                        <circle r="5" fill="#006DB7" opacity=".85">
                            <animateMotion dur="9s" repeatCount="indefinite" calcMode="linear">
                                <mpath href="#ar1" />
                            </animateMotion>
                        </circle>
                        <path id="ar1" d="M0,350 Q200,200 400,280 T800,240 T1200,300 T1400,200" fill="none" />

                        <circle r="4" fill="#2585cc" opacity=".75">
                            <animateMotion dur="13s" repeatCount="indefinite" calcMode="linear" begin="2s">
                                <mpath href="#ar2" />
                            </animateMotion>
                        </circle>
                        <path id="ar2" d="M100,700 Q400,500 700,420 T1300,460" fill="none" />

                        <circle r="4" fill="#006DB7" opacity=".6">
                            <animateMotion dur="11s" repeatCount="indefinite" calcMode="linear" begin="4.5s">
                                <mpath href="#ar3" />
                            </animateMotion>
                        </circle>
                        <path id="ar3" d="M1400,180 T700,300 T0,200" fill="none" />
                    </svg>
                </div>

                <div class="home-center">
                    <div class="home-logo-ring">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">
                            <rect x="1" y="3" width="15" height="13" rx="1" />
                            <path d="M16 8h4l3 4v4h-7V8z" />
                            <circle cx="5.5" cy="18.5" r="2.5" />
                            <circle cx="18.5" cy="18.5" r="2.5" />
                        </svg>
                    </div>

                    <div>
                        <div class="home-title">SNGT <span>Transport</span> Management</div>
                        <div class="home-sub" style="margin-top: 6px;">Intelligent Logistics Platform</div>
                    </div>

                    <p class="home-desc">Unified control over bookings, deliveries, routes and financials. Click any menu above to get started.</p>

                    <div class="home-stats">
                        <div class="stat-cell">
                            <div class="stat-num" id="stat-modules">—</div>
                            <div class="stat-lbl">Modules</div>
                        </div>
                        <div class="stat-cell">
                            <div class="stat-num" id="stat-branch"><%= LoginBranch %></div>
                            <div class="stat-lbl">Branch</div>
                        </div>
                        <div class="stat-cell">
                            <div class="stat-num" id="stat-year"><%= LoginYear %></div>
                            <div class="stat-lbl">Fin. Year</div>
                        </div>
                    </div>

                    <!-- Quick-launch buttons (populated by JS from first few leaf items) -->
                    <div class="home-quicklinks" id="quick-links"></div>

                    <div class="home-keys">
                        <span class="key-pill"><span class="key-badge">Ctrl+F</span> Search</span>
                        <span class="key-pill"><span class="key-badge">Ctrl+W</span> Close tab</span>
                        <span class="key-pill"><span class="key-badge">Esc</span> Close menu</span>
                    </div>
                    <div style="display: none">
                        <asp:Label runat="server" ID="lblSessionId"></asp:Label>
                        <asp:Label runat="server" ID="lblLog"></asp:Label>
                        <asp:Label runat="server" ID="lblUser"></asp:Label>
                    </div>
                </div>
            </div>

        </div>
    </div>

    <!-- Search overlay -->
    <div id="search-overlay">
        <div id="search-box-wrap">
            <div id="search-input-row">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <circle cx="11" cy="11" r="8" />
                    <line x1="21" y1="21" x2="16.65" y2="16.65" />
                </svg>
                <input id="search-inp" type="text" placeholder="Search modules, reports, masters…" autocomplete="off" />
                <button id="search-close-btn">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <line x1="18" y1="6" x2="6" y2="18" />
                        <line x1="6" y1="6" x2="18" y2="18" />
                    </svg>
                </button>
            </div>
            <div id="search-results"></div>
            <div id="search-empty">No results for "<span id="search-q-echo"></span>"</div>
        </div>
    </div>

    <script src="megamenu.js"></script>
</body>
</html>

