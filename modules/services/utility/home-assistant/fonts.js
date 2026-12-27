// Poppins, served from this machine
for (const [weight, file] of [[400, 'Regular'], [500, 'Medium'], [600, 'SemiBold']]) {
  const font = new FontFace('Poppins', `url(/local/dashboard/fonts/Poppins-${file}.ttf)`, { weight, display: 'swap' });
  font.load().then((f) => document.fonts.add(f));
}
