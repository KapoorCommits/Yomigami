
// YOMIGAMI_TOP_LAYER_V2: keep touch controls above site dialogs and popovers.
(() => {
  const host = document.querySelector('touchkit-root');
  if (!host || typeof host.showPopover !== 'function') return;
  host.setAttribute('popover', 'manual');
  for (const [name, value] of Object.entries({margin:'0', padding:'0', border:'0',
    background:'transparent', overflow:'visible', 'max-width':'none',
    'max-height':'none'})) host.style.setProperty(name, value, 'important');
  host.style.top = 'auto';
  let queued = false;
  function elevate() {
    queued = false;
    // A popover outside a native modal is inert. Keep controls within the active
    // modal, then promote them above it without changing the site's focus rules.
    const modals = [...document.querySelectorAll('dialog:modal')];
    const focused = document.activeElement?.closest?.('dialog:modal');
    const parent = focused || modals[modals.length - 1] || document.documentElement;
    if (host.parentElement !== parent) {
      if (host.matches(':popover-open')) host.hidePopover();
      parent.append(host);
    }
    if (!host.matches(':popover-open')) host.showPopover();
  }
  function schedule() {
    if (queued) return;
    queued = true;
    queueMicrotask(elevate);
  }
  document.addEventListener('toggle', (event) => {
    if (event.target === host) return;
    if (event.newState === 'open' && host.matches(':popover-open')) host.hidePopover();
    schedule();
  }, true);
  document.addEventListener('focusin', schedule, true);
  // Ignore ordinary feed/text updates. Only dialog changes or host removal
  // require scanning the document for modal ownership.
  new MutationObserver((records) => {
    if (!host.isConnected) return schedule();
    for (const record of records) {
      if (record.type === 'attributes') {
        if (record.target.matches('dialog')) { schedule(); return; }
      }
      // Native showModal emits toggle/open. Removing a modal disconnects
      // its keyboard host, already handled above. Ignore unrelated feed changes.
    }
  }).observe(document.documentElement,
    {childList:true, subtree:true, attributes:true, attributeFilter:['open']});
  elevate();
})();
