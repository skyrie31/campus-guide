// Actual Flutter startup only; no mocked Auth or hosted account mutations.
const fs = require('node:fs'), path = require('node:path');
const req = require('node:module').createRequire(path.resolve('next-app/package.json'));
const {chromium, expect} = req('@playwright/test');
const out = path.resolve('tmp/configuration-fix');
const base = process.env.FLUTTER_TEST_URL || 'http://127.0.0.1:4300';
let context, phase = 'startup';
const receipt = {};
async function open(page, target = base) {
  await page.goto(target);
  await page.locator('flutter-view').waitFor({state:'attached', timeout:60000});
  const enable = page.getByRole('button',{name:'Enable accessibility'});
  if (await enable.count()) await enable.dispatchEvent('click');
}
(async()=>{
  fs.mkdirSync(out,{recursive:true});
  context = await chromium.launchPersistentContext(path.join(out,'startup-profile-'+new URL(base).port),{
    channel:'msedge', headless:true, viewport:{width:390,height:844}
  });
  const page = await context.newPage();
  for (const [width,height] of [[390,844],[844,390],[768,1024]]) {
    phase = 'startup-'+width;
    await page.setViewportSize({width,height});
    await open(page);
    await expect(page.getByText('Welcome Back',{exact:true})).toBeVisible({timeout:60000});
    await expect(page.getByRole('button',{name:'Sign In',exact:true})).toBeEnabled();
    await expect(page.getByText(/SUPABASE|Dart defines|dart-define|Missing Flutter/)).toHaveCount(0);
    await expect(page.getByRole('button',{name:'Continue as Guest',exact:true})).toHaveCount(0);
    await page.screenshot({path:path.join(out,`login-${width}.png`)});
    await page.getByRole('button',{name:"Don't have an account? Register",exact:true}).click();
    await expect(page.getByLabel('Confirm password',{exact:true})).toBeVisible();
    await expect(page.getByRole('button',{name:'Create Account',exact:true})).toBeEnabled();
    await expect(page.getByText(/SUPABASE|Dart defines|dart-define|Missing Flutter/)).toHaveCount(0);
    await page.screenshot({path:path.join(out,`register-${width}.png`)});
  }
  phase = 'protected-entry';
  await open(page,base+'/#/campus');
  await expect(page.getByText('Welcome Back',{exact:true})).toBeVisible({timeout:60000});
  await expect(page.getByText('What can we help you find today?',{exact:true})).toHaveCount(0);
  Object.assign(receipt,{result:'PASS',viewports:['390x844','844x390','768x1024'],
    loginAndRegisterEnabled:true,technicalMessagesAbsent:true,guestAccessAbsent:true,
    unauthenticatedDeepLinkDenied:true,hostedAccountWrites:0});
})().catch(error=>{
  Object.assign(receipt,{result:'FAIL',phase,errorType:error.name});process.exitCode=1;
}).finally(async()=>{
  await context?.close();
  fs.writeFileSync(path.join(out,'startup-'+new URL(base).port+'.json'),JSON.stringify(receipt,null,2));
  console.log(JSON.stringify(receipt));
});
