/* Keep the shared masthead/navigation still during ordinary tab changes.
   Links remain normal Jekyll URLs, with full navigation as the fallback. */
(() => {
  const main = document.querySelector('#site-content');
  const navigation = document.querySelector('.site-navigation');
  if (!main || !navigation || !window.fetch || !window.AbortController) return;

  const pageLinks = [...navigation.querySelectorAll('a[href]')];
  const pages = new Set(pageLinks.map(link => new URL(link.href).pathname));
  const cache = new Map();
  let currentURL = location.href;
  let pending;
  let sequence = 0;

  function snapshot(doc) {
    const content = doc.querySelector('#site-content');
    if (!content) throw new Error('Not an academic website page');
    return {
      html: content.innerHTML,
      title: doc.title,
      canonical: doc.querySelector('link[rel="canonical"]')?.href,
      ogTitle: doc.querySelector('meta[property="og:title"]')?.content,
      ogURL: doc.querySelector('meta[property="og:url"]')?.content,
    };
  }

  cache.set(new URL(currentURL).pathname, snapshot(document));

  async function navigate(url, fromHistory = false) {
    pending?.abort();
    const controller = new AbortController();
    pending = controller;
    const navigationID = ++sequence;
    main.setAttribute('aria-busy', 'true');

    try {
      let page = cache.get(url.pathname);
      if (!page) {
        const response = await fetch(url.href, { signal: controller.signal });
        if (!response.ok || !response.headers.get('content-type')?.includes('text/html')) {
          throw new Error('Page unavailable');
        }
        page = snapshot(new DOMParser().parseFromString(await response.text(), 'text/html'));
        cache.set(url.pathname, page);
      }
      if (navigationID !== sequence) return;

      if (!fromHistory) history.pushState(null, '', url.href);
      main.innerHTML = page.html;
      document.title = page.title;
      const canonical = document.querySelector('link[rel="canonical"]');
      if (canonical && page.canonical) canonical.href = page.canonical;
      for (const [property, value] of [['og:title', page.ogTitle], ['og:url', page.ogURL]]) {
        const meta = document.querySelector(`meta[property="${property}"]`);
        if (meta && value) meta.content = value;
      }
      for (const link of pageLinks) {
        if (new URL(link.href).pathname === url.pathname) link.setAttribute('aria-current', 'page');
        else link.removeAttribute('aria-current');
      }
      currentURL = url.href;
      // The browser restores each history entry's scroll position after popstate.
      // Moving focus or scrolling here on Back/Forward races that restoration.
      if (!fromHistory) {
        main.focus({ preventScroll: true });
        window.scrollTo(0, 0);
      }
    } catch (error) {
      if (error.name !== 'AbortError' && navigationID === sequence) location.assign(url.href);
    } finally {
      if (navigationID === sequence) {
        pending = null;
        main.removeAttribute('aria-busy');
      }
    }
  }

  document.addEventListener('click', event => {
    if (event.defaultPrevented || event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
    const link = event.target.closest('a[href]');
    if (!link || link.target || link.hasAttribute('download')) return;
    if (!link.closest('.site-navigation') && !link.classList.contains('site-title')) return;
    const url = new URL(link.href);
    if (url.origin !== location.origin || url.search || url.hash || !pages.has(url.pathname)) return;
    event.preventDefault();
    if (url.href === currentURL && !pending) {
      window.scrollTo(0, 0);
      return;
    }
    navigate(url);
  });

  window.addEventListener('popstate', () => {
    const url = new URL(location.href);
    // Leave native in-page anchor history alone.
    if (url.pathname === new URL(currentURL).pathname && !pending) {
      currentURL = url.href;
      return;
    }
    // Cached pages render synchronously, before native scroll restoration.
    if (!url.search && pages.has(url.pathname) && cache.has(url.pathname)) navigate(url, true);
    else location.reload();
  });
})();
