// ==UserScript==
// @name         tdl linksite sender
// @namespace    https://github.com/nexusofficial-975/tdl-nexus
// @version      1.0
// @description  Send anime stream links from browser to tdl --receive
// @author       NEXUS
// @match        *://hianimes.se/*
// @match        *://*.hianimes.se/*
// @grant        none
// ==/UserScript==

(function() {
    'use strict';

    const TDL_PORT = 12345;
    const TDL_URL = `http://127.0.0.1:${TDL_PORT}/dl`;

    async function pickDirectory() {
        if (!window.showDirectoryPicker) {
            alert('Your browser does not support the File System Access API. Use Chrome/Edge in a secure context.');
            return null;
        }
        try {
            const handle = await window.showDirectoryPicker();
            return handle.path;
        } catch (err) {
            if (err.name === 'AbortError') return null;
            throw err;
        }
    }

    async function sendToTDL(url, dir) {
        const payload = {
            url: url,
            dir: dir,
            anime: true,
            dub: true,
            sub: false,
            season: '1',
            transcript: false,
            embed: true,
            transcript_lang: 'en'
        };

        try {
            const resp = await fetch(TDL_URL, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(payload)
            });
            const result = await resp.json();
            if (result.ok) {
                alert('tdl: download started in terminal. Check terminal window.');
            } else {
                alert('tdl error: ' + (result.error || result.stderr || 'unknown'));
            }
        } catch (err) {
            alert('Could not reach tdl receive server.\nMake sure you ran: tdl --receive\n\nError: ' + err.message);
        }
    }

    function findDownloadButtons() {
        // hianimes.se download buttons - adjust selectors as needed
        const buttons = document.querySelectorAll('a, button');
        return Array.from(buttons).filter(el => {
            const text = (el.textContent || '').toLowerCase();
            const href = el.getAttribute('href') || '';
            const cls = el.className || '';
            return (
                (text.includes('download') || text.includes('download now')) &&
                href.includes('stream/')
            ) || cls.includes('download');
        });
    }

    function intercept() {
        const buttons = findDownloadButtons();
        buttons.forEach(btn => {
            btn.addEventListener('click', async (e) => {
                // Only intercept if it looks like an anime stream link
                const href = btn.getAttribute('href') || btn.dataset.href || '';
                if (!href || !href.includes('stream/')) return;

                e.preventDefault();
                e.stopPropagation();

                const dir = await pickDirectory();
                if (!dir) return;

                await sendToTDL(href, dir);
            }, { once: true });
        });
    }

    // Run on load and also watch for dynamically added buttons
    intercept();
    const observer = new MutationObserver(() => intercept());
    observer.observe(document.body, { childList: true, subtree: true });

    console.log('[tdl-linksite] Userscript active. Click download buttons to send to tdl.');
})();
