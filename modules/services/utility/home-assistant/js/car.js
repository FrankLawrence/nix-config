// Car picture, battery (or power when the battery is unknown) and charging state
const car = variables.car, picture = variables.images.car;
const value = (id) => (id && states[id] && !['unknown', 'unavailable'].includes(states[id].state) ? states[id] : null);
const show = (s, digits) => Number(s.state).toFixed(digits) + ' ' + (s.attributes.unit_of_measurement || '');
const battery = value(car.battery), power = value(car.power);
const charging = (value(car.charging) || {}).state === 'on';
return '<div style="text-align:left">' +
  (picture
    ? '<img alt="" src="' + picture + '" style="display:block;width:100%;height:170px;object-fit:contain">'
    : '<div style="height:170px;border-radius:16px;background:var(--dash-raised);display:grid;place-items:center;font-size:13px;color:var(--secondary-text-color)">Your Car picture</div>') +
  '<div style="display:flex;justify-content:space-between;align-items:flex-end;margin-top:14px"><div style="font-size:36px;font-weight:500;line-height:1.1">' +
  (battery ? show(battery, 0) : power ? show(power, 1) : '–') + '</div><div style="text-align:right;line-height:1.4">' +
  (battery && power ? '<div style="font-weight:500">' + show(power, 1) + '</div>' : '') +
  '<div style="font-size:13px;color:var(--secondary-text-color)">' + (charging ? 'Charging' : 'Not charging') + '</div></div></div>' +
  (battery ? '<div style="height:12px;border-radius:6px;background:var(--dash-raised);overflow:hidden;margin-top:12px"><div style="height:100%;border-radius:6px;background:var(--success-color);width:' + Number(battery.state) + '%"></div></div>' : '') +
  '</div>';
