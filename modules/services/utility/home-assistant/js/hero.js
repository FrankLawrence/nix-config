// Living room picture. When the light is on, the "on" picture is
// tinted in the light's color and laid over the "off" picture.
const month = new Date().getMonth(), images = variables.images;
const season = month === 11 ? 'christmas' : ['winter', 'winter', 'spring', 'spring', 'spring', 'summer', 'summer', 'summer', 'autumn', 'autumn', 'autumn'][month];
const pick = (state) =>
  images['living-room-' + season + '-' + state] ||
  (season === 'christmas' && images['living-room-winter-' + state]) ||
  images['living-room-' + state];
const off = pick('off'), lit = pick('on');

const light = variables.light && states[variables.light];
const on = light && light.state === 'on';
const rgb = (on && light.attributes.rgb_color) || [255, 207, 138];
const level = on ? (light.attributes.brightness ?? 255) / 255 : 0;
const color = 'rgb(' + rgb.join(',') + ')';
const fill = 'position:absolute;inset:0;transition:opacity .6s;';

const base = off
  ? '<img alt="" src="' + off + '" style="' + fill + 'width:100%;height:100%;object-fit:cover">'
  : '<div style="' + fill + 'display:grid;place-items:center;color:var(--secondary-text-color);font-size:13px">Your living room picture</div>';
const glow = lit
  ? '<div style="' + fill + 'isolation:isolate;mix-blend-mode:screen;opacity:' + level + '"><img alt="" src="' + lit + '" style="width:100%;height:100%;object-fit:cover"><div style="' + fill + 'background:' + color + ';mix-blend-mode:multiply"></div></div>'
  : '<div style="' + fill + 'background:radial-gradient(ellipse at 50% 35%,' + color + ',transparent 75%);opacity:' + (on ? 0.2 + level * 0.5 : 0) + '"></div>';
// Darker at the top, so the clock stays readable
const shade = off ? '<div style="' + fill + 'background:linear-gradient(#0009,#0000 45%)"></div>' : '';

return base + glow + shade;
