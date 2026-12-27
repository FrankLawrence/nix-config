// Where everyone is, since when, and the battery of their phone
const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const place = (s) => (s === 'home' ? 'Home' : s === 'not_home' ? 'Away' : ['unknown', 'unavailable'].includes(s) ? 'Unknown' : s);
const people = Object.values(states).filter((s) => s.entity_id.startsWith('person.'));
if (!people.length) return 'Add your family under Settings > People';
return people.map((p) => {
  const name = p.attributes.friendly_name || p.entity_id;
  // The phone app names its battery sensor after its tracker
  const phone = (p.attributes.source || '').replace('device_tracker.', '');
  const battery = Number((states['sensor.' + phone + '_battery_level'] || {}).state);
  const since = new Date(p.last_changed).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', hour12: false });
  return '<div style="display:flex;align-items:center;gap:12px;padding:8px 0;text-align:left">' +
    '<span style="width:40px;height:40px;flex:none;border-radius:50%;background:var(--dash-raised);display:grid;place-items:center;font-weight:500">' + esc(name.slice(0, 1)) + '</span>' +
    '<span style="flex:1;min-width:0;line-height:1.35"><b style="display:block;font-weight:500">' + esc(name) + '</b>' +
    '<span style="font-size:13px;color:var(--secondary-text-color)">' + esc(place(p.state)) + ', since ' + since + '</span></span>' +
    (battery >= 0 ? '<span style="font-size:13px;color:var(' + (battery < 20 ? '--warning-color' : '--secondary-text-color') + ')">' + battery + ' %</span>' : '') +
    '</div>';
}).join('');
