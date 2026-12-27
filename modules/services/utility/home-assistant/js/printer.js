// Printer picture, progress and time left
const p = variables.printer, picture = variables.images.printer;
const get = (id) => (id && states[id] ? states[id].state : null);
const progress = Math.round(Number(get(p.progress)) || 0);
const finish = new Date(get(p.finish));
const left = isNaN(finish) ? '' : 'Ready at ' + finish.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', hour12: false });
return '<div style="text-align:left">' + (variables.compact ? '' :
  picture
    ? '<img alt="" src="' + picture + '" style="display:block;width:100%;height:360px;object-fit:cover;border-radius:16px;margin-bottom:16px">'
    : '<div style="height:360px;border-radius:16px;margin-bottom:16px;background:var(--dash-raised);display:grid;place-items:center;font-size:13px;color:var(--secondary-text-color)">Your Ender-3 V3 SE picture</div>') +
  '<div style="display:flex;justify-content:space-between;align-items:flex-end"><div><div style="font-size:13px;color:var(--secondary-text-color)">3D printer, ' + (get(p.state) || 'unknown') + '</div>' +
  '<div style="font-size:30px;font-weight:500;line-height:1.2">' + progress + ' %</div></div><div style="font-size:13px;color:var(--secondary-text-color)">' + left + '</div></div>' +
  '<div style="height:12px;border-radius:6px;background:var(--dash-raised);overflow:hidden;margin-top:10px"><div style="height:100%;border-radius:6px;background:var(--primary-color);width:' + progress + '%"></div></div></div>';
