const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(__dirname, '../next-app');
const pkg = JSON.parse(fs.readFileSync(path.join(root, 'package.json'), 'utf8'));
const lock = JSON.parse(fs.readFileSync(path.join(root, 'package-lock.json'), 'utf8'));
lock.packages[''].engines = pkg.engines;
for (const section of ['dependencies', 'devDependencies']) {
  for (const name of Object.keys(pkg[section])) {
    const version = JSON.parse(fs.readFileSync(path.join(root, 'node_modules', name, 'package.json'), 'utf8')).version;
    pkg[section][name] = version;
    lock.packages[''][section][name] = version;
  }
}
fs.writeFileSync(path.join(root, 'package.json'), JSON.stringify(pkg, null, 2) + '\n');
fs.writeFileSync(path.join(root, 'package-lock.json'), JSON.stringify(lock, null, 2) + '\n');
console.log('Pinned installed web dependency versions and lockfile root.');
