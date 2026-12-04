// Local Flutter web acceptance with synthetic Auth HTTP only; no hosted writes.
// Run from the repository root after the Flutter release build, served on :4300.
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const { createRequire } = require('node:module');
const { chromium } = createRequire(path.resolve('next-app/package.json'))('playwright');
const config = JSON.parse(fs.readFileSync('.env.flutter.json', 'utf8').replace(/^\uFEFF/, ''));
const catalog = JSON.parse(fs.readFileSync('next-app/src/data/catalog.json', 'utf8'));
const output = path.resolve('docs/verification/flutter-mandatory-auth-ui');
fs.mkdirSync(output, { recursive: true });
const encoded = value => Buffer.from(JSON.stringify(value)).toString('base64url');
function session() {
    const exp = Math.floor(Date.now() / 1000) + 3600;
    return { access_token: `${encoded({ alg: 'HS256' })}.${encoded({ sub: '00000000-0000-0000-0000-000000000001', exp, aud: 'authenticated' })}.campusguide-ui-test`,
        refresh_token: 'test', token_type: 'bearer', expires_in: 3600, expires_at: exp,
        user: { id: '00000000-0000-0000-0000-000000000001', aud: 'authenticated', role: 'authenticated', email: 'fixture@example.invalid',
            app_metadata: {}, user_metadata: {}, created_at: '2026-12-04T00:00:00Z', email_confirmed_at: '2026-12-04T00:00:00Z' } };
}
(async () => {
    const browser = await chromium.launch({ channel: 'msedge', headless: true });
    let loginRequests = 0, signupRequests = 0, personalWrites = 0, unhandled = 0;
    let rejectLoginOnce = true;
    const errors = [];
    let latestPage, phase = 'initial';
    try {
        async function open(viewport) {
            const context = await browser.newContext({ viewport, deviceScaleFactor: 1 });
            await context.route('**/*', async (route) => {
                const request = route.request(), url = new URL(request.url());
                const isBackend = url.pathname.startsWith('/auth/v1/') || url.pathname.startsWith('/rest/v1/');
                if (!isBackend)
                    return route.continue();
                // Fail closed if the compiled app/configuration target differs. Never let
                // synthetic registration or sign-in reach any real backend project.
                if (url.origin !== new URL(config.SUPABASE_URL).origin) {
                    unhandled++;
                    return route.abort();
                }
                const headers = { 'access-control-allow-origin': '*', 'access-control-allow-headers': '*', 'access-control-allow-methods': '*' };
                if (request.method() === 'OPTIONS')
                    return route.fulfill({ status: 204, headers });
                let body, status = 200;
                if (url.pathname === '/auth/v1/token') {
                    loginRequests++;
                    if (rejectLoginOnce) {
                        rejectLoginOnce = false;
                        status = 503;
                        body = { msg: 'Synthetic service unavailable' };
                    }
                    else {
                        body = session();
                    }
                }
                else if (url.pathname === '/auth/v1/signup') {
                    signupRequests++;
                    const user = { ...session().user };
                    delete user.email_confirmed_at;
                    body = { user };
                }
                else if (url.pathname === '/auth/v1/user')
                    body = session().user;
                else if (url.pathname === '/auth/v1/logout')
                    body = {};
                else if (url.pathname === '/rest/v1/campus_content')
                    body = catalog;
                else if (['/rest/v1/favorites', '/rest/v1/personal_notes'].includes(url.pathname)) {
                    if (request.method() !== 'GET')
                        personalWrites++;
                    body = [];
                }
                else {
                    unhandled++;
                    status = 400;
                    body = { code: 'MOCK_UNHANDLED' };
                }
                await route.fulfill({ status, headers, contentType: 'application/json', body: JSON.stringify(body) });
            });
            const page = await context.newPage();
            latestPage = page;
            page.on('pageerror', error => errors.push(error.message));
            await page.goto('http://127.0.0.1:4300/');
            await page.locator('flutter-view').waitFor({ state: 'attached', timeout: 60000 });
            const enable = page.getByRole('button', { name: 'Enable accessibility' });
            if (await enable.count())
                await enable.dispatchEvent('click');
            return { context, page };
        }
        async function enter(page, label, value) {
            await page.getByLabel(label, { exact: true }).click();
            await page.waitForTimeout(200);
            await page.keyboard.press('ControlOrMeta+A');
            await page.keyboard.type(value, { delay: 20 });
            await page.waitForTimeout(200);
        }
        async function waitLogin(page) {
            await page.getByText('Welcome Back', { exact: true }).waitFor({ timeout: 60000 });
        }
        const { context, page } = await open({ width: 390, height: 844 });
        await waitLogin(page);
        assert.equal(await page.getByRole('button', { name: 'Sign In', exact: true }).isEnabled(), true);
        assert.equal(await page.getByRole('button', { name: 'Continue as Guest', exact: true }).count(), 0);
        assert.equal(await page.getByRole('button', { name: 'Retry Connection', exact: true }).count(), 0);
        assert.equal(await page.getByText(/Missing Flutter Supabase configuration|Unable to connect to CampusGuide/).count(), 0);
        await page.waitForTimeout(350);
        await page.screenshot({ path: path.join(output, 'phone-login.png') });
        await page.getByRole('button', { name: "Don't have an account? Register", exact: true }).click();
        await page.getByLabel('Confirm password', { exact: true }).waitFor();
        await page.waitForTimeout(350);
        await page.screenshot({ path: path.join(output, 'phone-register.png') });
        await enter(page, 'Email address', 'fixture@example.invalid');
        await enter(page, 'Password', 'x'.repeat(12));
        await enter(page, 'Confirm password', 'x'.repeat(12));
        phase = 'signup';
        await page.getByRole('button', { name: 'Create Account', exact: true }).click();
        await page.getByText('Check your email to confirm your account, then sign in.', { exact: true }).last().waitFor();
        await page.getByRole('button', { name: 'Already have an account? Login', exact: true }).click();
        await waitLogin(page);
        await enter(page, 'Email address', 'fixture@example.invalid');
        await enter(page, 'Password', 'x'.repeat(12));
        phase = 'after login';
        await page.getByRole('button', { name: 'Sign In', exact: true }).click();
        await page.getByText('Unable to connect to CampusGuide. Please check your internet connection and try again.', { exact: true }).last().waitFor();
        await page.getByRole('button', { name: 'Retry Connection', exact: true }).click();
        phase = 'home after ' + (phase === 'after login' ? 'login' : phase);
        await page.getByText('What can we help you find today?', { exact: true }).waitFor();
        // Real browser reload retains SDK local storage, while server identity stays synthetic.
        phase = 'reload';
        await page.reload();
        await page.locator('flutter-view').waitFor({ state: 'attached' });
        const enable = page.getByRole('button', { name: 'Enable accessibility' });
        if (await enable.count())
            await enable.dispatchEvent('click');
        phase = 'home after ' + (phase === 'after login' ? 'login' : phase);
        await page.getByText('What can we help you find today?', { exact: true }).waitFor();
        await page.getByRole('button', { name: 'Student account', exact: true }).click();
        await page.getByRole('button', { name: 'Logout', exact: true }).click();
        await waitLogin(page);
        assert.equal(await page.getByRole('button', { name: 'Continue as Guest', exact: true }).count(), 0);
        assert.equal(await page.getByText('What can we help you find today?', { exact: true }).count(), 0);
        // A browser reload/deep-link attempt after logout must still pass Login.
        await page.goto('http://127.0.0.1:4300/#/campus');
        await page.locator('flutter-view').waitFor({ state: 'attached' });
        const reenable = page.getByRole('button', { name: 'Enable accessibility' });
        if (await reenable.count())
            await reenable.dispatchEvent('click');
        await waitLogin(page);
        assert.equal(await page.getByText('What can we help you find today?', { exact: true }).count(), 0);
        await context.close();
        const tablet = await open({ width: 768, height: 1024 });
        await waitLogin(tablet.page);
        await tablet.page.waitForTimeout(350);
        await tablet.page.screenshot({ path: path.join(output, 'tablet-login.png') });
        await tablet.page.getByRole('button', { name: "Don't have an account? Register", exact: true }).click();
        await tablet.page.getByLabel('Confirm password', { exact: true }).waitFor();
        await tablet.page.waitForTimeout(350);
        await tablet.page.screenshot({ path: path.join(output, 'tablet-register.png') });
        await tablet.context.close();
        assert.equal(loginRequests, 2);
        assert.equal(signupRequests, 1);
        assert.equal(personalWrites, 0);
        assert.equal(unhandled, 0);
        assert.equal(errors.length, 0);
        console.log(JSON.stringify({ result: 'PASS', browser: 'Edge', viewports: ['390x844', '768x1024'], synthetic_signup_requests: signupRequests, synthetic_login_requests: loginRequests,
            network_retry_recovery: true, sdk_session_survives_browser_reload: true, logout_to_login: true, unauthenticated_home_and_deep_link_denied: true, guest_access_absent: true, hosted_requests: 0, personal_writes: personalWrites, page_errors: errors.length,
            screenshots: ['phone-login.png', 'phone-register.png', 'tablet-login.png', 'tablet-register.png'] }));
    }
    catch (error) {
        console.log(JSON.stringify({ phase, loginRequests, signupRequests, personalWrites, unhandled, pageErrors: errors }));
        if (latestPage && !latestPage.isClosed()) {
            console.log((await latestPage.locator('body').innerText()).slice(0, 1600));
            await latestPage.screenshot({ path: 'tmp/flutter-browser-failure.png' });
        }
        throw error;
    }
    finally {
        await browser.close();
    }
})().catch(error => { console.error(error.message); process.exitCode = 1; });
