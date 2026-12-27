// Light text on a picture, the theme's text color on the placeholder
const picture = Object.keys(variables.images).some((name) => name.startsWith('living-room'));
const now = new Date();
return '<div style="text-align:left;color:' + (picture ? '#fff' : 'var(--primary-text-color)') + '">' +
  '<div style="font-size:clamp(34px,8cqw,54px);line-height:1.1;letter-spacing:-1px">' + now.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', hour12: false }) + '</div>' +
  '<div style="font-size:15px">' + now.toLocaleDateString('en-GB', { weekday: 'long', day: 'numeric', month: 'long' }) + '</div></div>';
