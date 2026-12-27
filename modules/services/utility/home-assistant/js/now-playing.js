// Picture of the speaker that is playing, with the current track
const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const speakers = variables.speakers;
const state = (s) => (states[s.entity] || {}).state;
const current = speakers.find((s) => state(s) === 'playing') || speakers.find((s) => state(s) === 'paused') || speakers[0];
const media = (states[current.entity] || { attributes: {} }).attributes;
const picture = variables.images[current.image];
const status = { playing: 'Playing on ', paused: 'Paused on ' }[state(current)] || '';
return '<div style="display:flex;align-items:center;gap:16px;text-align:left">' +
  (picture
    ? '<img alt="" src="' + picture + '" style="width:84px;height:84px;object-fit:contain;flex:none">'
    : '<div style="width:84px;height:84px;flex:none;border-radius:16px;background:var(--dash-raised);display:grid;place-items:center"><ha-icon icon="mdi:speaker"></ha-icon></div>') +
  '<div style="min-width:0;line-height:1.45"><div style="font-size:13px;color:var(--secondary-text-color)">' + esc(status + current.name) + '</div>' +
  '<div style="font-size:16px;font-weight:500;overflow:hidden;text-overflow:ellipsis">' + esc(media.media_title || 'Nothing playing') + '</div>' +
  '<div style="font-size:13px;color:var(--secondary-text-color)">' + esc(media.media_artist || '') + '</div></div></div>';
