/* megamenu.js – SNGT TMS Mega-Menu Portal
   Fixes: mega column scroll, topbar chip links open in iframe tab,
          quick-launch home tiles, improved search, keyboard nav.
*/
(function () {
    'use strict';

    /* ── Icons ───────────────────────────────────────────────────── */
    var IC = {
        page:   '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>',
        folder: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z"/></svg>',
        arrow:  '<svg class="nav-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><polyline points="6 9 12 15 18 9"/></svg>',
        close:  '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>',
        bolt:   '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"/></svg>',
        truck:  '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="1" y="3" width="15" height="13" rx="1"/><path d="M16 8h4l3 4v4h-7V8z"/><circle cx="5.5" cy="18.5" r="2.5"/><circle cx="18.5" cy="18.5" r="2.5"/></svg>'
    };

    /* ── DOM refs ────────────────────────────────────────────────── */
    var navMenu        = document.getElementById('nav-menu');
    var megaPanels     = document.getElementById('mega-panels');
    var megaBackdrop   = document.getElementById('mega-backdrop');
    var tabBar         = document.getElementById('tab-bar');
    var frames         = document.getElementById('frames');
    var homeScreen     = document.getElementById('home-screen');
    var loadBar        = document.getElementById('load-bar');
    var clockEl        = document.getElementById('topnav-clock');
    var searchOverlay  = document.getElementById('search-overlay');
    var searchInp      = document.getElementById('search-inp');
    var searchResults  = document.getElementById('search-results');
    var searchEmpty    = document.getElementById('search-empty');
    var searchQEcho    = document.getElementById('search-q-echo');
    var searchTrigger  = document.getElementById('search-trigger');
    var searchCloseBtn = document.getElementById('search-close-btn');
    var quickLinks     = document.getElementById('quick-links');

    /* ── State ───────────────────────────────────────────────────── */
    var tabs         = [];
    var activeTabId  = null;
    var openPanelId  = null;
    var allLeafItems = [];   // {text, url, breadcrumb[]}

    /* ── Clock ───────────────────────────────────────────────────── */
    function tick() {
        var d=new Date(), h=d.getHours(), m=d.getMinutes(), s=d.getSeconds();
        clockEl.textContent=(h<10?'0':'')+h+':'+(m<10?'0':'')+m+':'+(s<10?'0':'')+s;
    }
    tick(); setInterval(tick,1000);

    /* ── Home stats from server vars ─────────────────────────────── */
    function setEl(id, val) { var el=document.getElementById(id); if(el && val) el.textContent=val; }
    setEl('stat-branch',  window.__BRANCH__);
    setEl('stat-year',    window.__FIN_YEAR__);

    /* ── Load bar ────────────────────────────────────────────────── */
    function barStart() {
        loadBar.style.transition='none'; loadBar.style.width='0'; loadBar.style.opacity='1';
        setTimeout(function(){ loadBar.style.transition='width .4s,opacity .3s'; loadBar.style.width='45%'; },20);
    }
    function barFinish() {
        loadBar.style.width='100%';
        setTimeout(function(){ loadBar.style.opacity='0'; loadBar.style.width='0'; },500);
    }

    /* ══════════════════════════════════════════════════════════════
       TABS
    ══════════════════════════════════════════════════════════════ */
    function genId() { return 't'+Date.now()+Math.floor(Math.random()*9999); }

    function openTab(url, title, bc) {
        var sessionId = document.getElementById('lblSessionId').innerText;
        url = url.replace('$$$$$', sessionId);
        // Reuse existing tab with same URL
        for (var i=0; i<tabs.length; i++) {
            if (tabs[i].url===url) { activateTab(tabs[i].id); return; }
        }
        var id   = genId();
        var pane = document.createElement('div');
        pane.className='frame-pane'; pane.dataset.tabId=id;

        var iframe=document.createElement('iframe');
        iframe.title=title;
        iframe.setAttribute('sandbox','allow-same-origin allow-scripts allow-forms allow-popups allow-top-navigation');
        pane.appendChild(iframe);
        frames.appendChild(pane);

        tabs.push({id:id, title:title, url:url, pane:pane, iframe:iframe, bc:bc||['Home',title]});
        renderTabs();
        activateTab(id);
        barStart();
        iframe.src=(url.indexOf('http')===0||url.indexOf('//')===0)?url:url.replace(/\\/g,'/');
        iframe.onload=barFinish;
    }

    function activateTab(id) {
        activeTabId=id;
        var panes=frames.querySelectorAll('.frame-pane');
        for(var i=0;i<panes.length;i++) panes[i].classList.toggle('active', panes[i].dataset.tabId===id);
        var tabs2=tabBar.querySelectorAll('.tab');
        for(var j=0;j<tabs2.length;j++) tabs2[j].classList.toggle('active', tabs2[j].dataset.tabId===id);
        homeScreen.style.display='none';
    }

    function closeTab(id, e) {
        if(e) e.stopPropagation();
        var idx=-1;
        for(var i=0;i<tabs.length;i++){if(tabs[i].id===id){idx=i;break;}}
        if(idx===-1) return;
        tabs[idx].pane.parentNode.removeChild(tabs[idx].pane);
        tabs.splice(idx,1);
        renderTabs();
        if(activeTabId===id){
            if(tabs.length>0) activateTab(tabs[Math.max(0,idx-1)].id);
            else { activeTabId=null; homeScreen.style.display='flex'; }
        }
    }

    function renderTabs() {
        tabBar.innerHTML='';
        tabs.forEach(function(t){
            var div=document.createElement('div');
            div.className='tab'+(t.id===activeTabId?' active':'');
            div.dataset.tabId=t.id; div.title=t.title;

            var lbl=document.createElement('span');
            lbl.textContent=t.title.length>26?t.title.substring(0,24)+'\u2026':t.title;
            div.appendChild(lbl);

            var x=document.createElement('span');
            x.className='tab-x'; x.innerHTML=IC.close; x.title='Close (Ctrl+W)';
            (function(tid){ x.addEventListener('click',function(e){closeTab(tid,e);}); })(t.id);

            div.addEventListener('click',function(){activateTab(t.id);});
            div.appendChild(x);
            tabBar.appendChild(div);
        });
    }

    /* ── Public helpers for HTML onclick ────────────────────────── */
    window.portalOpenTab  = openTab;
    window.portalShowHome = function() {
        activeTabId=null;
        var panes=frames.querySelectorAll('.frame-pane');
        for(var i=0;i<panes.length;i++) panes[i].classList.remove('active');
        var t2=tabBar.querySelectorAll('.tab');
        for(var j=0;j<t2.length;j++) t2[j].classList.remove('active');
        homeScreen.style.display='flex';
        closeAllPanels();
    };

    /* ══════════════════════════════════════════════════════════════
       TOPBAR CHIPS → open in tab (not full navigation)
    ══════════════════════════════════════════════════════════════ */
    function wireChip(chipId, url, title) {
        var el = document.getElementById(chipId);
        if (!el) return;
        el.style.cursor = 'pointer';
        el.addEventListener('click', function(e) {
            e.preventDefault();
            closeAllPanels();
            openTab(url, title, ['Home', title]);
        });
    }
    // Wire after DOM ready (chips are in markup, URLs hardcoded here to match markup)
    //wireChip('chip-branch',   'frmBranchCategory.aspx',                   'Branch Category');
    //wireChip('chip-year',     'frmFinYear.aspx',                           'Financial Year');
    wireChip('chip-tracking', 'NewPages/Tracking/tracking_lrNew.aspx',     'Tracking');

    /* ══════════════════════════════════════════════════════════════
       XML → MENU TREE
    ══════════════════════════════════════════════════════════════ */
    function getUrl(itemEl) {
        var ch=itemEl.children;
        for(var i=0;i<ch.length;i++){
            if(ch[i].tagName==='userdata' && ch[i].getAttribute('name')==='app_url')
                return ch[i].textContent.trim()||null;
        }
        return null;
    }

    function parseItem(itemEl, bc) {
        var text=itemEl.getAttribute('text');
        if(!text||!text.trim()||text.indexOf('DUM$$')===0||text==='Favourites'||text==='LogOut') return null;

        var childEls=[];
        var ch=itemEl.children;
        for(var i=0;i<ch.length;i++){if(ch[i].tagName==='item') childEls.push(ch[i]);}

        var url=getUrl(itemEl);
        var myBc=bc.concat([text]);
        var node={text:text, url:url, children:[]};

        childEls.forEach(function(c){
            var child=parseItem(c, myBc);
            if(child) node.children.push(child);
        });

        if(!node.children.length && url)
            allLeafItems.push({text:text, url:url, breadcrumb:myBc});

        return node;
    }

    function parseMenu(xmlStr) {
        var parser=new DOMParser();
        var doc=parser.parseFromString(xmlStr,'text/xml');
        var menuEl=doc.querySelector('menu');
        if(!menuEl) return [];
        var result=[];
        var ch=menuEl.children;
        for(var i=0;i<ch.length;i++){
            if(ch[i].tagName!=='item') continue;
            var node=parseItem(ch[i],[]);
            if(node) result.push(node);
        }
        return result;
    }

    /* ══════════════════════════════════════════════════════════════
       BUILD NAV + MEGA PANELS
    ══════════════════════════════════════════════════════════════ */
    function buildNav(data) {
        data.forEach(function(topNode, idx) {
            var panelId='mp_'+idx;
            var hasMega=topNode.children.length>0;

            var navItem=document.createElement('div');
            navItem.className='nav-item';

            var trigger=document.createElement('div');
            trigger.className='nav-trigger';
            trigger.innerHTML=escHtml(topNode.text)+(hasMega?'&nbsp;'+IC.arrow:'');
            navItem.appendChild(trigger);
            navMenu.appendChild(navItem);

            if(!hasMega){
                if(topNode.url){
                    (function(u,t){ trigger.addEventListener('click',function(){ openTab(u,t,[t]); }); })(topNode.url,topNode.text);
                }
                return;
            }

            /* ── Mega panel ── */
            var panel=document.createElement('div');
            panel.className='mega-panel'; panel.id=panelId;

            /* accent stripe via CSS ::before, so just build inner */
            var inner=document.createElement('div');
            inner.className='mega-inner';
            panel.appendChild(inner);
            megaPanels.appendChild(panel);

            buildColumns(inner, topNode.children, [topNode.text]);

            /* open/close */
            (function(pid, ni){
                trigger.addEventListener('click',function(e){
                    e.stopPropagation();
                    openPanelId===pid ? closeAllPanels() : openPanel(pid, ni);
                });
            })(panelId, navItem);
        });
    }

    function buildColumns(inner, children, ancBc) {
        children.forEach(function(colNode){
            var col=document.createElement('div');
            col.className='mega-group';

            var title=document.createElement('div');
            title.className='mega-group-title';
            title.innerHTML=IC.folder+'<span>'+escHtml(colNode.text)+'</span>';
            col.appendChild(title);

            var colBc=ancBc.concat([colNode.text]);
            if(colNode.url) col.appendChild(makeLink(colNode, colBc));

            if(colNode.children.length>0){
                var hasSubGroups=colNode.children.some(function(c){return c.children.length>0;});
                if(hasSubGroups){
                    colNode.children.forEach(function(sub){
                        var subBc=colBc.concat([sub.text]);
                        if(sub.children.length>0){
                            var sg=document.createElement('div');
                            sg.className='mega-subgroup';
                            var sgt=document.createElement('div');
                            sgt.className='mega-subgroup-title';
                            sgt.textContent=sub.text;
                            sg.appendChild(sgt);
                            if(sub.url) sg.appendChild(makeLink(sub,subBc));
                            sub.children.forEach(function(leaf){
                                sg.appendChild(makeLink(leaf,subBc.concat([leaf.text])));
                            });
                            col.appendChild(sg);
                        } else {
                            col.appendChild(makeLink(sub,subBc));
                        }
                    });
                } else {
                    colNode.children.forEach(function(leaf){
                        col.appendChild(makeLink(leaf,colBc.concat([leaf.text])));
                    });
                }
            }
            inner.appendChild(col);
        });
    }

    function makeLink(node, bc) {
        var div=document.createElement('div');
        div.className='mega-link';
        var dot=document.createElement('span'); dot.className='ml-dot';
        var txt=document.createElement('span'); txt.textContent=node.text;
        div.appendChild(dot); div.appendChild(txt);
        if(node.url){
            (function(u,t,b){
                div.addEventListener('click',function(e){
                    e.stopPropagation();
                    closeAllPanels();
                    openTab(u,t,b);
                });
            })(node.url, node.text, bc);
        }
        return div;
    }

    function Logout() {
        var rp = confirm("Are you sure want to logout")
        if (rp == true) {
            try {
                $.ajax({
                    type: "POST",
                    url: "DestroySession.aspx/ClearYourSessionValue",
                    data: "{}",
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    success: function (msg) {
                        window.location.replace("FrmRloginmain.aspx");
                    }
                });
            }
            catch (er) {
                alert(er.message.toString());
            }
        }
    }
    /* ══════════════════════════════════════════════════════════════
       PANEL OPEN / CLOSE
    ══════════════════════════════════════════════════════════════ */
    function openPanel(panelId, navItem) {
        closeAllPanels();
        openPanelId=panelId;
        document.getElementById(panelId).classList.add('visible');
        megaBackdrop.classList.add('visible');
        navItem.classList.add('open');
    }
    function closeAllPanels() {
        document.querySelectorAll('.mega-panel.visible').forEach(function(p){p.classList.remove('visible');});
        megaBackdrop.classList.remove('visible');
        document.querySelectorAll('.nav-item.open').forEach(function(n){n.classList.remove('open');});
        openPanelId=null;
    }
    megaBackdrop.addEventListener('click', closeAllPanels);

    /* ══════════════════════════════════════════════════════════════
       SEARCH OVERLAY
    ══════════════════════════════════════════════════════════════ */
    function openSearch() { closeAllPanels(); searchOverlay.classList.add('open'); searchInp.value=''; renderSearchResults(''); searchInp.focus(); }
    function closeSearch(){ searchOverlay.classList.remove('open'); }

    searchTrigger.addEventListener('click', openSearch);
    searchCloseBtn.addEventListener('click', closeSearch);
    searchOverlay.addEventListener('click', function(e){ if(e.target===searchOverlay) closeSearch(); });

    var sTm=null;
    searchInp.addEventListener('input', function(){ clearTimeout(sTm); sTm=setTimeout(function(){renderSearchResults(searchInp.value.trim());},80); });

    function renderSearchResults(q) {
        searchResults.innerHTML='';
        searchEmpty.style.display='none';
        if(!q) return;

        var ql=q.toLowerCase();
        var matched=[];
        for(var i=0;i<allLeafItems.length;i++){
            if(allLeafItems[i].text.toLowerCase().indexOf(ql)!==-1) matched.push(allLeafItems[i]);
            if(matched.length>=40) break;
        }

        if(!matched.length){ searchQEcho.textContent=q; searchEmpty.style.display=''; return; }

        matched.forEach(function(item){
            var div=document.createElement('div'); div.className='sr-item';
            var icon=document.createElement('div'); icon.className='sri-icon'; icon.innerHTML=IC.page;
            var info=document.createElement('div'); info.className='sri-text';
            var nameEl=document.createElement('div'); nameEl.className='sri-name';
            var idx2=item.text.toLowerCase().indexOf(ql);
            nameEl.innerHTML=escHtml(item.text.substring(0,idx2))+'<span class="hl">'+escHtml(item.text.substring(idx2,idx2+q.length))+'</span>'+escHtml(item.text.substring(idx2+q.length));
            var pathEl=document.createElement('div'); pathEl.className='sri-path';
            pathEl.textContent=item.breadcrumb.slice(0,-1).join(' › ');
            info.appendChild(nameEl); info.appendChild(pathEl);
            div.appendChild(icon); div.appendChild(info);
            (function(u,t,b){ div.addEventListener('click',function(){ closeSearch(); openTab(u,t,b); }); })(item.url,item.text,item.breadcrumb);
            searchResults.appendChild(div);
        });
    }

    /* ══════════════════════════════════════════════════════════════
       QUICK-LAUNCH TILES on home screen
       (picks 4 important leaf items: Booking, DDM, Voucher, Tracking)
    ══════════════════════════════════════════════════════════════ */
    var QUICK_KEYWORDS = ['Booking', 'Loading Sheet', 'LHPV', 'Parkdispatch', 'Receive', 'DDM', 'Tracking', 'Party', 'Vehicle'];

    function buildQuickLinks() {
        if(!quickLinks) return;
        var added=0;
        QUICK_KEYWORDS.forEach(function(kw){
            if(added>=6) return;
            for(var i=0;i<allLeafItems.length;i++){
                if(allLeafItems[i].text.toLowerCase().indexOf(kw.toLowerCase())!==-1){
                    var item=allLeafItems[i];
                    var btn=document.createElement('div');
                    btn.className='ql-btn';
                    btn.innerHTML=IC.bolt+'<span>'+escHtml(item.text)+'</span>';
                    (function(u,t,b){ btn.addEventListener('click',function(){ openTab(u,t,b); }); })(item.url,item.text,item.breadcrumb);
                    quickLinks.appendChild(btn);
                    added++; break;
                }
            }
        });
    }

    /* ══════════════════════════════════════════════════════════════
       KEYBOARD SHORTCUTS
    ══════════════════════════════════════════════════════════════ */
    document.addEventListener('keydown',function(e){
        if(e.key==='Escape'){ if(searchOverlay.classList.contains('open')){closeSearch();}else{closeAllPanels();} }
        if(e.ctrlKey&&e.key==='f'){ e.preventDefault(); openSearch(); }
        if(e.ctrlKey&&e.key==='w'){ e.preventDefault(); if(activeTabId) closeTab(activeTabId); }
    });

    /* ── Util ───────────────────────────────────────────────────── */
    function escHtml(s){ return s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); }

    /* ══════════════════════════════════════════════════════════════
       LOGOUT
    ══════════════════════════════════════════════════════════════ */
    window.Logout = function () {
        if (!confirm('Are you sure you want to logout?')) return;
        try {
            var xhr = new XMLHttpRequest();
            xhr.open('POST', 'DestroySession.aspx/ClearYourSessionValue', true);
            xhr.setRequestHeader('Content-Type', 'application/json; charset=utf-8');
            xhr.onreadystatechange = function () {
                if (xhr.readyState === 4) {
                    if (xhr.status === 200) {
                        window.location.replace('FrmRloginmain.aspx');
                    } else {
                        alert('Logout failed: ' + xhr.status + ' ' + xhr.statusText);
                    }
                }
            };
            xhr.send('{}');
        } catch (er) {
            alert(er.message ? er.message.toString() : 'Logout error');
        }
    };


    /* ══════════════════════════════════════════════════════════════
       INIT
    ══════════════════════════════════════════════════════════════ */
    function init(xmlStr) {
        var data=parseMenu(xmlStr);
        buildNav(data);
        setEl('stat-modules', String(allLeafItems.length));
        buildQuickLinks();
    }

    if(window.__MENU_XML__){
        init(window.__MENU_XML__);
    } else {
        var xhr = new XMLHttpRequest();
        var fileName = document.getElementById('lblUser').innerText + 'Menu.xml';

        xhr.open('GET', fileName, true);
        //xhr.open('GET','menu.xml',true);
        xhr.onreadystatechange=function(){ if(xhr.readyState===4&&xhr.status===200) init(xhr.responseText); };
        xhr.send();
    }

})();
