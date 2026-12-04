// Isolated rendered-app review. All Auth/REST requests are fulfilled locally.
const fs = require('node:fs'), path = require('node:path'), assert = require('node:assert/strict');
const { execFileSync } = require('node:child_process');
const flutterSdk = process.env.FLUTTER_ROOT || path.dirname(path.dirname(execFileSync('where.exe', ['flutter'], { encoding: 'utf8' }).trim().split(/\r?\n/)[0]));
const { chromium } = require('node:module').createRequire(path.resolve('next-app/package.json'))('playwright');
const config = JSON.parse(fs.readFileSync('.env.flutter.json', 'utf8').replace(/^\uFEFF/, ''));
const catalog = JSON.parse(fs.readFileSync('next-app/src/data/catalog.json', 'utf8'));
const stage = process.argv[2] || 'after';
assert(['before', 'after'].includes(stage));
const dir = process.env.CAMPUSGUIDE_SCREENSHOT_DIR ? path.resolve(process.env.CAMPUSGUIDE_SCREENSHOT_DIR) : path.resolve('docs/verification/flutter-redesign', stage);
fs.mkdirSync(dir, { recursive: true });
const enc = x => Buffer.from(JSON.stringify(x)).toString('base64url');
function session() { const exp = Math.floor(Date.now() / 1000) + 3600; return { access_token: `${enc({ alg: 'HS256' })}.${enc({ sub: '00000000-0000-0000-0000-000000000001', exp })}.campusguide-ui-test`, refresh_token: 'test', token_type: 'bearer', expires_in: 3600, expires_at: exp, user: { id: '00000000-0000-0000-0000-000000000001', aud: 'authenticated', role: 'authenticated', email: 'fixture@example.invalid', app_metadata: {}, user_metadata: {}, created_at: '2026-12-05T00:00:00Z', email_confirmed_at: '2026-12-05T00:00:00Z' } }; }
(async () => {
    const browser = await chromium.launch({ channel: 'msedge', headless: true });
    const screenshots = [], errors = [];
    let location = 'launch', requests = 0, writes = 0;
    let favs = new Set(['LOC001', 'PROC001']), notes = [{ id: '00000000-0000-0000-0000-000000000011', content_id: 'LOC001', body: 'Orientation reminder', updated_at: '2026-12-05T00:00:00Z' }], failPrivate = false;
    const context = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
    const page = await context.newPage();
    page.on('pageerror', e => errors.push(e.message));
    page.setDefaultTimeout(10000);
    try {
        await context.route('**/*', async (route) => {
            const req = route.request(), u = new URL(req.url());
            if (u.hostname === 'fonts.gstatic.com')
                return route.fulfill({ path: path.join(flutterSdk, 'bin/cache/artifacts/material_fonts/roboto-regular.ttf'), headers: { 'access-control-allow-origin': '*' }, contentType: 'font/ttf' });
            if (u.hostname === 'www.gstatic.com' && u.pathname.startsWith('/flutter-canvaskit/')) {
                const relative = u.pathname.split('/').slice(3).join('/');
                assert(/^(chromium\/)?canvaskit\.(js|wasm)$/.test(relative));
                return route.fulfill({ path: path.resolve('build/web/canvaskit', relative), headers: { 'access-control-allow-origin': '*' }, contentType: relative.endsWith('.wasm') ? 'application/wasm' : 'text/javascript' });
            }
            if (!u.pathname.startsWith('/auth/v1/') && !u.pathname.startsWith('/rest/v1/'))
                return route.continue();
            assert.equal(u.origin, new URL(config.SUPABASE_URL).origin, 'Mismatched project; backend traffic must remain mocked');
            requests++;
            const headers = { 'access-control-allow-origin': '*', 'access-control-allow-headers': '*', 'access-control-allow-methods': '*' };
            if (req.method() === 'OPTIONS')
                return route.fulfill({ status: 204, headers });
            let body = {}, status = 200;
            if (u.pathname === '/auth/v1/token')
                body = session();
            else if (u.pathname === '/auth/v1/user')
                body = session().user;
            else if (u.pathname === '/auth/v1/logout')
                body = {};
            else if (u.pathname === '/auth/v1/signup') {
                body = { user: { ...session().user, email_confirmed_at: null } };
            }
            else if (u.pathname === '/rest/v1/campus_content')
                body = catalog;
            else {
                const table = u.pathname.split('/').at(-1), q = u.searchParams;
                if (['campus_nav_nodes','campus_nav_edges','campus_location_navigation'].includes(table)) {
                    status = 404;
                    body = { code: 'PGRST205', message: 'Prepared navigation migration not applied in fixture' };
                }
                else if (failPrivate) {
                    status = 400;
                    body = { code: 'MOCK_FAILURE', message: 'Synthetic connection error' };
                }
                else if (table === 'favorites') {
                    if (req.method() === 'GET') {
                        const kind = q.get('campus_content.kind');
                        body = [...favs].filter(id => !kind || kind === 'eq.' + catalog.find(x => x.id === id).kind).map(id => ({ content_id: id, campus_content: catalog.find(x => x.id === id) }));
                    }
                    else if (req.method() === 'POST') {
                        writes++;
                        const data = req.postDataJSON();
                        if (favs.has(data.content_id)) {
                            status = 409;
                            body = { code: '23505', message: 'Duplicate' };
                        }
                        else {
                            favs.add(data.content_id);
                            body = [];
                        }
                    }
                    else if (req.method() === 'DELETE') {
                        writes++;
                        const id = q.get('content_id')?.slice(3);
                        favs.delete(id);
                        notes = notes.filter(n => n.content_id !== id);
                        body = [];
                    }
                }
                else if (table === 'personal_notes') {
                    if (req.method() === 'GET')
                        body = notes;
                    else if (req.method() === 'POST') {
                        writes++;
                        const data = req.postDataJSON();
                        const n = { id: '00000000-0000-0000-0000-000000000012', content_id: data.content_id, body: data.body };
                        notes.push(n);
                        body = n;
                    }
                    else if (req.method() === 'PATCH') {
                        writes++;
                        const n = notes.find(n => q.get('id') === 'eq.' + n.id);
                        n.body = req.postDataJSON().body;
                        body = n;
                    }
                    else if (req.method() === 'DELETE') {
                        writes++;
                        const n = notes.find(n => q.get('id') === 'eq.' + n.id);
                        notes = notes.filter(x => x !== n);
                        body = { id: n.id };
                    }
                }
                else
                    throw new Error('Unhandled mock backend request');
            }
            await route.fulfill({ status, headers, contentType: 'application/json', body: JSON.stringify(body) });
        });
        async function enable() {
            await page.locator('flutter-view').waitFor({ state: 'attached', timeout: 60000 });
            const e = page.getByRole('button', { name: 'Enable accessibility' });
            if (await e.count())
                await e.dispatchEvent('click');
        }
        async function shot(name) { location = name; await page.mouse.move(2, 2); await page.waitForTimeout(700); await page.screenshot({ path: path.join(dir, name + '.png') }); screenshots.push(name); console.log('Captured ' + stage + '/' + name); }
        async function click(text) {
            if (['Home', 'Campus', 'Ask', 'Info'].includes(text)) {
                const name = new RegExp('^' + text + '(?:$| Tab [1-4] of 4$)');
                await page.getByRole('tab', { name }).or(page.getByRole('button', { name })).or(page.getByText(text, { exact: true })).first().click();
                await page.mouse.move(2, 2);
                await page.waitForTimeout(500);
                return;
            }
            const escaped = text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
            let item = page.getByText(new RegExp('^' + escaped + '(?:\\s|$)')).or(page.getByLabel(new RegExp('(?:^|\\n)' + escaped + '(?:\\s|$)'))).last();
            for (let i = 0; i < 16; i++) {
                if (await item.count()) {
                    const b = await item.boundingBox();
                    if (b && b.y >= 40 && b.y + b.height < 804)
                        break;
                }
                await page.mouse.move(195, 650);
                const box = await item.count() ? await item.boundingBox() : null;
                await page.mouse.wheel(0, box && box.y < 40 ? -300 : 300);
                await page.waitForTimeout(150);
            }
            await item.click({ timeout: 10000 });
            await page.waitForTimeout(350);
        }
        async function button(name) { await page.getByRole('button', { name: new RegExp('^' + name), exact: false }).first().click(); await page.mouse.move(5, 5); await page.waitForTimeout(500); }
        async function back() {
            const b = page.getByRole('button', { name: 'Back', exact: true });
            if (await b.count())
                await b.first().click();
            else
                await page.mouse.click(35, 35);
            await page.waitForTimeout(400);
        }
        async function type(label, value) { const input = page.getByLabel(label, { exact: true }); await input.click(); await page.waitForTimeout(200); await page.keyboard.press('ControlOrMeta+A'); await page.keyboard.type(value, { delay: 12 }); await page.waitForTimeout(200); }
        await page.goto('http://127.0.0.1:4300/');
        await enable();
        if (stage === 'after') {
            await page.getByText('Your campus assistant', { exact: true }).waitFor();
            await page.waitForTimeout(400);
            await page.screenshot({ path: path.join(dir, 'splash.png') });
            screenshots.push('splash');
        }
        await page.getByText('Welcome Back', { exact: true }).waitFor({ timeout: 60000 });
        await shot('login');
        await click("Don't have an account? Register");
        await shot('register');
        if (stage === 'after') {
            await type('Email address', 'fixture@example.invalid');
            await type('Password', 'x'.repeat(12));
            await type('Confirm password', 'x'.repeat(12));
            await button('Create Account');
            await page.getByText('Check your email to confirm your account, then sign in.', { exact: true }).waitFor();
            await shot('register-confirmation');
        }
        await click('Already have an account? Login');
        await type('Email address', 'fixture@example.invalid');
        await type('Password', 'x'.repeat(12));
        await button('Sign In');
        await page.getByText('What can we help you find today?', { exact: true }).waitFor();
        await shot('home');
        await click('Campus');
        await shot('campus');
        if (process.env.CAMPUSGUIDE_ROUTE_REVIEW === 'true') {
            await click('Walking directions');
            await shot('directions');
            await click('Full-screen map');
            await shot('directions-fullscreen');
            await back();
            await back();
        }
        await click(catalog.find(x => x.id === 'LOC001').title);
        await shot('location');
        await back();
        await page.mouse.wheel(0, -2000);
        await page.waitForTimeout(300);
        // Both versions expose fullscreen through the icon; its semantics was unlabeled before.
        if (await page.getByRole('button', { name: 'Expand campus map', exact: true }).count())
            await button('Expand campus map');
        else {
            const canvas = page.getByText('Pinch to zoom', { exact: true }).last();
            await canvas.scrollIntoViewIfNeeded();
            const box = await canvas.boundingBox();
            await page.mouse.click(Math.min(350, box.x + box.width + 45), box.y + box.height / 2);
            await page.waitForTimeout(400);
        }
        await shot('full-map');
        if (stage === 'after') {
            await button('Zoom in');
            await button('Zoom out');
            await button('Reset map');
        }
        await back();
        await click('Home');
        // Open the app's existing procedures and saved-record destinations.
        await click('Procedures');
        await shot('procedures');
        await click(catalog.find(x => x.id === 'PROC001').title);
        await shot('procedure-detail');
        await back();
        await back();
        await click('Ask');
        await shot('faq');
        await click(catalog.find(x => x.kind === 'faq').title);
        await shot('faq-answer');
        await click('Info');
        await shot('information');
        await click(catalog.find(x => x.kind === 'information').title);
        await shot('information-detail');
        await back();
        await click('Home');
        await click('Favorites');
        await shot('favorites');
        await button('Personal notes');
        await shot('notes');
        await click('Edit');
        await shot('note-editor');
        await click('Cancel');
        await click('Delete');
        await shot('note-delete');
        await click('Cancel');
        if (stage === 'after') {
            await click('Add note');
            await type('Personal note', 'Synthetic new reminder');
            await click('Save');
            assert(notes.some(n => n.body === 'Synthetic new reminder'));
            await click('Edit');
            await type('Personal note', 'Synthetic revised reminder');
            await click('Save');
            assert(notes.some(n => n.body === 'Synthetic revised reminder'));
            await click('Delete');
            await click('Delete');
            assert(!notes.some(n => n.body === 'Synthetic revised reminder'));
        }
        await back();
        await back();
        await button('Student account');
        await shot('account');
        await back();
        // Search can be reached from the home search affordance in both versions.
        if (await page.getByLabel('Search campus information', { exact: true }).count())
            await page.getByLabel('Search campus information', { exact: true }).click();
        else
            await click('Search campus, offices, procedures...');
        await page.waitForTimeout(400);
        await shot('search');
        const input = page.locator('input').first();
        await input.click();
        await page.waitForTimeout(200);
        await page.keyboard.type('Library', { delay: 20 });
        await page.waitForTimeout(250);
        await shot('search-results');
        await page.keyboard.press('ControlOrMeta+A');
        await page.keyboard.type('zzzzzz', { delay: 20 });
        await page.waitForTimeout(250);
        await shot('search-empty');
        await back();
        await button('Personal notes');
        notes = [];
        await button('Refresh saved records');
        await shot('notes-empty');
        failPrivate = true;
        await button('Refresh saved records');
        await shot('records-error');
        failPrivate = false;
        await back();
        favs.clear();
        await click('Favorites');
        await shot('favorites-empty');
        await back();
        if (stage === 'after') {
            await page.setViewportSize({ width: 1024, height: 900 });
            await page.waitForTimeout(750);
            await page.mouse.move(990, 500);
            await page.mouse.wheel(0, -2500);
            await page.waitForTimeout(350);
            await shot('tablet-home');
            await click('Campus');
            await shot('tablet-campus');
            await click('Info');
            await shot('tablet-information');
            await click('Home');
            // A save/remove cycle uses only intercepted in-memory fixtures.
            await click('Campus');
            await page.mouse.wheel(0, -2000);
            await page.waitForTimeout(300);
            await page.getByRole('button', { name: 'Add to favorites', exact: true }).first().click();
            await page.mouse.move(5, 5);
            await page.waitForTimeout(500);
            assert(favs.size === 1);
            await page.getByRole('button', { name: 'Remove from favorites', exact: true }).first().click();
            await click('Remove');
            assert(favs.size === 0);
            await click('Home');
            await page.reload();
            await enable();
            await page.getByText('What can we help you find today?', { exact: true }).waitFor();
            await button('Student account');
            await click('Logout');
            await page.getByText('Welcome Back', { exact: true }).waitFor();
            await shot('tablet-login');
            await click("Don't have an account? Register");
            await shot('tablet-register');
            await click('Already have an account? Login');
            for (const [w, h] of [[320, 568], [360, 640], [412, 915], [600, 960], [768, 1024], [844, 390]]) {
                await page.setViewportSize({ width: w, height: h });
                await shot('login-' + w + 'x' + h);
            }
            await page.goto('http://127.0.0.1:4300/#/campus');
            await enable();
            await page.getByText('Welcome Back', { exact: true }).waitFor();
            assert.equal(await page.getByText('What can we help you find today?', { exact: true }).count(), 0);
        }
        assert.equal(errors.length, 0);
        const receipt = { result: 'PASS', stage, screenshots, requests_intercepted: requests, synthetic_writes: writes, hosted_requests: 0, page_errors: errors.length };
        fs.writeFileSync(path.join(dir, 'result.json'), JSON.stringify(receipt, null, 2) + '\n');
        console.log(JSON.stringify(receipt));
    }
    catch (e) {
        console.log(JSON.stringify({ location, error: e.message, errors }));
        console.log((await page.locator('body').innerText()).slice(0, 1600));
        console.log(await page.locator('[aria-label]').evaluateAll(nodes => nodes.map(n => ({ role: n.getAttribute('role'), label: n.getAttribute('aria-label') })).slice(-35)));
        await page.screenshot({ path: 'tmp/flutter-redesign/failure-' + stage + '.png' });
        throw e;
    }
    finally {
        await browser.close();
    }
})().catch(e => { console.error(e.message); process.exitCode = 1; });
