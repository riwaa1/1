const fs = require('fs');
const p = '.github/workflows/build-apk.yml';
const w = fs.readFileSync(p, 'utf8');
const checks = [
  ['workflow builds debug and release', /assembleDebug assembleRelease/.test(w)],
  ['Node dependency cache enabled', /cache: npm/.test(w)],
  ['Gradle cache enabled', /cache: gradle/.test(w)],
  ['preflight checks build inputs', /Verify build inputs[\s\S]*test -f index\.html/.test(w)],
  ['runs both test suites before build', /npm test[\s\S]*npm run test:native[\s\S]*Create fresh Android project/.test(w)],
  ['checks debug APK output exists', /test -s app\/build\/outputs\/apk\/debug\/app-debug\.apk/.test(w)],
  ['checks unsigned release output exists', /test -s app\/build\/outputs\/apk\/release\/app-release-unsigned\.apk/.test(w)],
  ['uploads debug APK', /name: riwaa-debug-apk/.test(w)],
  ['uploads unsigned release APK', /name: riwaa-release-unsigned-apk/.test(w)],
];
for (const [name, ok] of checks) console.log(`${ok ? 'PASS' : 'FAIL'} ${name}`);
const fails = checks.filter(x => !x[1]).length;
console.log(`${checks.length-fails}/${checks.length} CI workflow checks passed`);
process.exit(fails ? 1 : 0);
