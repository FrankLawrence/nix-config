// One chip per person entity
const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const place = (s) => (s === 'home' ? 'Home' : s === 'not_home' ? 'Away' : ['unknown', 'unavailable'].includes(s) ? 'Unknown' : s);
const people = Object.values(states).filter((s) => s.entity_id.startsWith('person.'));
if (!people.length) return 'Add your family under Settings > People';
return '<div style="display:flex;flex-wrap:wrap;gap:8px">' + people.map((p) => {
  const name = p.attributes.friendly_name || p.entity_id;
  const face = p.attributes.entity_picture
    ? '<img alt="" src="' + esc(p.attributes.entity_picture) + '" style="width:40px;height:40px;border-radius:50%;object-fit:cover">'
    : '<span style="width:40px;height:40px;border-radius:50%;background:var(--dash-raised);display:grid;place-items:center;font-weight:500">' + esc(name.slice(0, 1)) + '</span>';
  return '<div style="display:flex;align-items:center;gap:10px;padding:4px 16px 4px 4px;border-radius:24px;background:var(--ha-card-background);text-align:left;line-height:1.3">' + face +
    '<span><b style="display:block;font-weight:500">' + esc(name) + '</b><span style="font-size:13px;color:var(--secondary-text-color)">' + esc(place(p.state)) + '</span></span></div>';
}).join('') + '</div>';
