import os

os.makedirs('branding', exist_ok=True)

logo_svg = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512">
  <defs>
    <radialGradient id="bg" cx="50%" cy="50%" r="70%">
      <stop offset="0%" stop-color="#18224c"/>
      <stop offset="100%" stop-color="#0a0c16"/>
    </radialGradient>
    <filter id="glow" x="-20%" y="-20%" width="140%" height="140%">
      <feGaussianBlur stdDeviation="12" result="blur"/>
      <feComposite in="SourceGraphic" in2="blur" operator="over"/>
    </filter>
  </defs>
  <rect width="512" height="512" fill="url(#bg)"/>

  <!-- Glowing Board Container -->
  <rect x="56" y="56" width="400" height="400" rx="48" fill="#0e1428" stroke="#ff3278" stroke-width="8" filter="url(#glow)"/>

  <!-- Grid Lines -->
  <line x1="189" y1="76" x2="189" y2="436" stroke="#00dcff" stroke-width="6" stroke-linecap="round"/>
  <line x1="322" y1="76" x2="322" y2="436" stroke="#00dcff" stroke-width="6" stroke-linecap="round"/>
  <line x1="76" y1="189" x2="436" y2="189" stroke="#00dcff" stroke-width="6" stroke-linecap="round"/>
  <line x1="76" y1="322" x2="436" y2="322" stroke="#00dcff" stroke-width="6" stroke-linecap="round"/>

  <!-- X and O pieces -->
  <!-- Top Center: O -->
  <circle cx="256" cy="132" r="38" fill="none" stroke="#ff325a" stroke-width="16" filter="url(#glow)"/>
  <!-- Center Left: X -->
  <path d="M 96 215 L 149 268 M 149 215 L 96 268" stroke="#00dcff" stroke-width="16" stroke-linecap="round" filter="url(#glow)"/>
  <path d="M 96 215 L 149 268 M 149 215 L 96 268" stroke="#ffffff" stroke-width="4" stroke-linecap="round"/>
  <!-- Bottom Right: O -->
  <circle cx="380" cy="380" r="38" fill="none" stroke="#ff325a" stroke-width="16" filter="url(#glow)"/>
</svg>'''

app_icon_svg = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512">
  <defs>
    <radialGradient id="bg_icon" cx="30%" cy="30%" r="80%">
      <stop offset="0%" stop-color="#0066ff" stop-opacity="0.3"/>
      <stop offset="50%" stop-color="#0a0c16"/>
      <stop offset="100%" stop-color="#ff0055" stop-opacity="0.3"/>
    </radialGradient>
    <filter id="glow_icon" x="-25%" y="-25%" width="150%" height="150%">
      <feGaussianBlur stdDeviation="14" result="blur"/>
      <feComposite in="SourceGraphic" in2="blur" operator="over"/>
    </filter>
  </defs>
  <rect width="512" height="512" fill="url(#bg_icon)"/>

  <!-- Board -->
  <rect x="64" y="64" width="384" height="384" rx="44" fill="#0f1423" stroke="#00dcff" stroke-width="8" filter="url(#glow_icon)"/>

  <!-- Grid -->
  <line x1="192" y1="84" x2="192" y2="428" stroke="#00dcff" stroke-width="6" stroke-linecap="round"/>
  <line x1="320" y1="84" x2="320" y2="428" stroke="#00dcff" stroke-width="6" stroke-linecap="round"/>
  <line x1="84" y1="192" x2="428" y2="192" stroke="#00dcff" stroke-width="6" stroke-linecap="round"/>
  <line x1="84" y1="320" x2="428" y2="320" stroke="#00dcff" stroke-width="6" stroke-linecap="round"/>

  <!-- Pieces -->
  <!-- (0,0) X -->
  <path d="M 100 108 L 156 164 M 156 108 L 100 164" stroke="#00dcff" stroke-width="15" stroke-linecap="round" filter="url(#glow_icon)"/>
  <!-- (1,0) O -->
  <circle cx="256" cy="136" r="35" fill="none" stroke="#ff325a" stroke-width="15" filter="url(#glow_icon)"/>
  <!-- (2,0) X -->
  <path d="M 356 108 L 412 164 M 412 108 L 356 164" stroke="#00dcff" stroke-width="15" stroke-linecap="round" filter="url(#glow_icon)"/>
  <!-- (1,1) O -->
  <circle cx="256" cy="256" r="35" fill="none" stroke="#ff325a" stroke-width="15" filter="url(#glow_icon)"/>
  <!-- (2,2) X -->
  <path d="M 356 356 L 412 412 M 412 356 L 356 412" stroke="#00dcff" stroke-width="15" stroke-linecap="round" filter="url(#glow_icon)"/>
</svg>'''

banner_svg = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 500" width="1024" height="500">
  <defs>
    <radialGradient id="bg_banner" cx="30%" cy="40%" r="80%">
      <stop offset="0%" stop-color="#0066ff" stop-opacity="0.4"/>
      <stop offset="50%" stop-color="#0a0c16"/>
      <stop offset="100%" stop-color="#ff0055" stop-opacity="0.4"/>
    </radialGradient>
    <filter id="glow_banner" x="-25%" y="-25%" width="150%" height="150%">
      <feGaussianBlur stdDeviation="12" result="blur"/>
      <feComposite in="SourceGraphic" in2="blur" operator="over"/>
    </filter>
  </defs>
  <rect width="1024" height="500" fill="url(#bg_banner)"/>

  <!-- Title Text -->
  <text x="64" y="160" font-family="Arial, sans-serif" font-weight="900" font-size="64" fill="#ffffff">TIC TAC TOE</text>
  <text x="64" y="235" font-family="Arial, sans-serif" font-weight="900" font-size="64" fill="#00dcff" filter="url(#glow_banner)">NEON BATTLE</text>
  <text x="64" y="300" font-family="Arial, sans-serif" font-weight="700" font-size="28" fill="#c0d0ff">Ultimate Glow Edition • Multiplayer &amp; AI</text>

  <!-- Feature Board on Right -->
  <g transform="translate(520, 40)">
    <rect width="440" height="420" rx="36" fill="#0f1423" stroke="#00dcff" stroke-width="6" filter="url(#glow_banner)"/>
    <line x1="146" y1="40" x2="146" y2="380" stroke="#00dcff" stroke-width="5" stroke-linecap="round"/>
    <line x1="293" y1="40" x2="293" y2="380" stroke="#00dcff" stroke-width="5" stroke-linecap="round"/>
    <line x1="40" y1="140" x2="400" y2="140" stroke="#00dcff" stroke-width="5" stroke-linecap="round"/>
    <line x1="40" y1="280" x2="400" y2="280" stroke="#00dcff" stroke-width="5" stroke-linecap="round"/>

    <!-- O at (1,0) -->
    <circle cx="220" cy="90" r="32" fill="none" stroke="#ff325a" stroke-width="14" filter="url(#glow_banner)"/>
    <!-- X at (0,1) -->
    <path d="M 68 178 L 118 228 M 118 178 L 68 228" stroke="#00dcff" stroke-width="14" stroke-linecap="round" filter="url(#glow_banner)"/>
    <!-- O at (2,1) -->
    <circle cx="346" cy="210" r="32" fill="none" stroke="#ff325a" stroke-width="14" filter="url(#glow_banner)"/>
    <!-- X at (1,2) -->
    <path d="M 195 308 L 245 358 M 245 308 L 195 358" stroke="#00dcff" stroke-width="14" stroke-linecap="round" filter="url(#glow_banner)"/>
  </g>
</svg>'''

with open('branding/app_logo.svg', 'w') as f:
    f.write(logo_svg)

with open('branding/app_icon_512.svg', 'w') as f:
    f.write(app_icon_svg)

with open('branding/feature_graphic_1024_500.svg', 'w') as f:
    f.write(banner_svg)

print("Generated all SVG branding assets successfully!")
