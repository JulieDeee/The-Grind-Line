// Original vector app icons for the P12.2 visual revision. White glyphs on rich gradients,
// one rounded-square shape, a soft top light and a glyph shadow, drawn on a 100 x 100 grid.
(function () {
  let n = 0;
  const C = {
    GrindLine: ['#3ddc97', '#04805a', 'Grind Line'],
    Wallet:    ['#ffd36b', '#cf8607', 'Wallet'],
    Maps:      ['#3fd5c5', '#0b7d74', 'Maps'],
    Contacts:  ['#b3bfcf', '#5f6f86', 'Contacts'],
    Shopping:  ['#4f8ff9', '#1b3fb5', 'Shopping'],
    Inventory: ['#c79563', '#6f421c', 'Inventory'],
    Home:      ['#ff905f', '#c4401a', 'Home'],
    Community: ['#ff6f6f', '#c11f3c', 'Community'],
    Messages:  ['#55c9fb', '#0a80d2', 'Messages'],
    Garage:    ['#4d5566', '#161a22', 'Garage'],
    Skills:    ['#b28dff', '#6a2fd4', 'Skills'],
    Business:  ['#5b8fd6', '#17366b', 'Business'],
  };
  const glyph = {
    GrindLine: (bg) => `
      <g transform="translate(50 51) scale(1.2) translate(-48.5 -52)">
        <path d="M27.5 24 C22 30 21 44 28 57 C35 70 46 77 58 79 C66 80 72 77 74 72 L75 69 Q76 65 72 63 L63 59 Q59 58 57 61 L54 65 C47 62 40 55 36 47 L40 44 Q43 42 42 38 L38 28 Q36 24 32 24 Z" fill="#fff"/>
      </g>`,
    Wallet: (bg) => `
      <rect x="29" y="22" width="40" height="22" rx="4" fill="#1d3557" transform="rotate(-8 49 33)"/>
      <rect x="27" y="27" width="40" height="22" rx="4" fill="#2f6fd6"/>
      <rect x="20" y="35" width="60" height="42" rx="9" fill="#fff"/>
      <rect x="54" y="47" width="27" height="18" rx="7" fill="#f2e3c2"/>
      <circle cx="63" cy="56" r="3.6" fill="#cf8607"/>`,
    Maps: (bg) => `
      <path d="M19 52 L37 46 L37 80 L19 86 Z" fill="#fff" fill-opacity=".62"/>
      <path d="M37 46 L63 52 L63 86 L37 80 Z" fill="#fff" fill-opacity=".86"/>
      <path d="M63 52 L81 46 L81 80 L63 86 Z" fill="#fff" fill-opacity=".62"/>
      <path d="M50 14 C62 14 70 22.5 70 34 C70 48 50 66 50 66 C50 66 30 48 30 34 C30 22.5 38 14 50 14 Z" fill="#fff"/>
      <circle cx="50" cy="34" r="7.2" fill="${bg}"/>`,
    Contacts: (bg) => `
      <circle cx="50" cy="38" r="14.5" fill="#fff"/>
      <path d="M23 80 C23 64 35 57 50 57 C65 57 77 64 77 80 Z" fill="#fff"/>`,
    Shopping: (bg) => `
      <path d="M40 41 V34 a10 10 0 0 1 20 0 V41" fill="none" stroke="#fff" stroke-width="5" stroke-linecap="round"/>
      <path d="M27 38 H73 Q76 38 76.4 41 L79.6 76 Q80 81 75 81 H25 Q20 81 20.4 76 L23.6 41 Q24 38 27 38 Z" fill="#fff"/>
      <circle cx="40" cy="47" r="3" fill="${bg}"/>
      <circle cx="60" cy="47" r="3" fill="${bg}"/>
`,
    Inventory: (bg) => `
      <path d="M50 19 L80 34 L50 49 L20 34 Z" fill="#fff"/>
      <path d="M20 34 L50 49 L50 83 L20 68 Z" fill="#fff" fill-opacity=".8"/>
      <path d="M50 49 L80 34 L80 68 L50 83 Z" fill="#fff" fill-opacity=".64"/>
      <path d="M35 26.5 L65 41.5" stroke="${bg}" stroke-opacity=".35" stroke-width="5"/>
      <path d="M65 41.5 V56" stroke="#fff" stroke-opacity=".5" stroke-width="5"/>`,
    Home: (bg) => `
      <rect x="62" y="24" width="8" height="16" rx="1.5" fill="#fff"/>
      <path d="M50 20 L82 47 Q84 49 81 49 H74 V77 Q74 81 70 81 H30 Q26 81 26 77 V49 H19 Q16 49 18 47 Z" fill="#fff" stroke="#fff" stroke-width="3" stroke-linejoin="round"/>
      <rect x="43" y="58" width="14" height="23" rx="3.5" fill="${bg}"/>`,
    Community: (bg) => `
      <circle cx="28" cy="44" r="9" fill="#fff" fill-opacity=".78"/>
      <path d="M12 76 C12 66 19 60 28 60 C37 60 44 66 44 76 Z" fill="#fff" fill-opacity=".78"/>
      <circle cx="72" cy="44" r="9" fill="#fff" fill-opacity=".78"/>
      <path d="M56 76 C56 66 63 60 72 60 C81 60 88 66 88 76 Z" fill="#fff" fill-opacity=".78"/>
      <circle cx="50" cy="36" r="12.5" fill="#fff" stroke="${bg}" stroke-width="3"/>
      <path d="M29 81 C29 66 38 57 50 57 C62 57 71 66 71 81 Z" fill="#fff" stroke="${bg}" stroke-width="3" stroke-linejoin="round"/>`,
    Messages: (bg) => `
      <path d="M50 20 C69 20 82 31.5 82 46 C82 60.5 69 72 50 72 C45.5 72 41.3 71.4 37.4 70.2 L22 79 L26.5 64.6 C21.2 59.9 18 53.3 18 46 C18 31.5 31 20 50 20 Z" fill="#fff"/>
      <circle cx="36" cy="46" r="4.6" fill="${bg}"/>
      <circle cx="50" cy="46" r="4.6" fill="${bg}"/>
      <circle cx="64" cy="46" r="4.6" fill="${bg}"/>`,
    Garage: (bg) => `
      <path d="M15 45 L50 21 L85 45 V78 Q85 82 81 82 H19 Q15 82 15 78 Z" fill="#fff" stroke="#fff" stroke-width="3" stroke-linejoin="round"/>
      <rect x="27" y="49" width="46" height="33" rx="3" fill="${bg}"/>
      <rect x="31" y="54" width="38" height="5" rx="2" fill="#fff" fill-opacity=".9"/>
      <rect x="31" y="62.5" width="38" height="5" rx="2" fill="#fff" fill-opacity=".9"/>
      <rect x="31" y="71" width="38" height="5" rx="2" fill="#fff" fill-opacity=".9"/>
      <rect x="31" y="79.5" width="38" height="2.5" rx="1" fill="#fff" fill-opacity=".9"/>`,
    Skills: (bg) => `
      <path d="M30 50 V65 Q50 78 70 65 V50 L50 60 Z" fill="#fff" fill-opacity=".85"/>
      <path d="M50 24 L86 41 L50 58 L14 41 Z" fill="#fff" stroke="#fff" stroke-width="2.5" stroke-linejoin="round"/>
      <path d="M78 45 V63" stroke="#fff" stroke-width="3" stroke-linecap="round"/>
      <path d="M74.5 62 h7 l1.5 9 h-10 z" fill="#fff"/>`,
    Business: (bg) => `
      <rect x="21" y="65" width="15" height="16" rx="3.5" fill="#fff" fill-opacity=".72"/>
      <rect x="42.5" y="55" width="15" height="26" rx="3.5" fill="#fff" fill-opacity=".86"/>
      <rect x="64" y="45" width="15" height="36" rx="3.5" fill="#fff"/>
      <path d="M22 51 L40 35 L52 43.5 L73 23.5" fill="none" stroke="#fff" stroke-width="6.5" stroke-linecap="round" stroke-linejoin="round"/>
      <path d="M61 19.5 H78 V36.5" fill="none" stroke="#fff" stroke-width="6.5" stroke-linecap="round" stroke-linejoin="round"/>`,
  };
  function icon(name, size, opts) {
    opts = opts || {};
    const c = C[name];
    const id = 'ic' + (++n);
    const r = 23;
    return `<svg class="appicon" width="${size}" height="${size}" viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg" aria-label="${c[2]}">
      <defs>
        <linearGradient id="${id}g" x1="0" y1="0" x2="0.35" y2="1"><stop offset="0" stop-color="${c[0]}"/><stop offset="1" stop-color="${c[1]}"/></linearGradient>
        <linearGradient id="${id}h" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity=".30"/><stop offset=".48" stop-color="#fff" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity=".10"/></linearGradient>
        <filter id="${id}s" x="-20%" y="-20%" width="140%" height="140%"><feDropShadow dx="0" dy="1.6" stdDeviation="1.6" flood-color="#000" flood-opacity=".24"/></filter>
      </defs>
      <rect width="100" height="100" rx="${r}" fill="url(#${id}g)"/>
      <rect width="100" height="100" rx="${r}" fill="url(#${id}h)"/>
      <g filter="url(#${id}s)">${glyph[name](c[1])}</g>
      <rect x=".6" y=".6" width="98.8" height="98.8" rx="${r - 0.6}" fill="none" stroke="#fff" stroke-opacity=".16" stroke-width="1.2"/>
    </svg>`;
  }
  window.ICON_NAMES = Object.keys(C);
  window.ICON_LABEL = (k) => C[k][2];
  window.icon = icon;
  // Fill every element marked data-icon="Name" data-size="54".
  window.addEventListener('DOMContentLoaded', () => {
    document.querySelectorAll('[data-icon]').forEach((el) => {
      el.innerHTML = icon(el.dataset.icon, +(el.dataset.size || 54)) + el.innerHTML;
    });
  });
})();
