#!/usr/bin/env python3
"""Exercise the live overview without creating or closing user windows."""
import argparse
import json
from pathlib import Path
import subprocess
import time


def main(artifacts):
    artifacts.mkdir(parents=True, exist_ok=True)
    prefix = ['qs', '-p', str(Path.home() / '.config/quickshell/nucleus-shell'), 'ipc', 'call']
    def ipc(method, *args):
        return subprocess.check_output(prefix + ['overview', method] + [str(a) for a in args], text=True, timeout=8).strip()
    def state(): return json.loads(ipc('status'))
    def active(): return json.loads(subprocess.check_output(['hyprctl', 'activewindow', '-j'], text=True))
    def wait(test, message):
        end = time.monotonic() + 8
        while time.monotonic() < end:
            current = state()
            if test(current): return current
            time.sleep(.1)
        raise AssertionError(message + ': ' + json.dumps(state(), ensure_ascii=False))
    def key(name, modifiers=''):
        assert state()['open'] and state()['views'] == 1, 'Keyboard input requires a ready overview'
        for direction in ['down', 'up']:
            subprocess.run(['hyprctl', 'dispatch', f'hl.dsp.send_key_state({{mods="{modifiers}",key="{name}",state="{direction}"}})'], check=True, stdout=subprocess.DEVNULL)
        time.sleep(.05)
    def restore(address):
        if address:
            subprocess.run(['hyprctl', 'dispatch', 'hl.dsp.focus({window="address:' + address + '"})'], check=True, stdout=subprocess.DEVNULL)
    original = active()
    initial = state()
    monitors = json.loads(subprocess.check_output(['hyprctl', 'monitors', '-j'], text=True))
    screen = next((m['name'] for m in monitors if m.get('focused')), monitors[0]['name'])
    checks = []
    try:
        ipc('open', screen)
        opened = wait(lambda s: s['views'] == 1 and s['previews'] > 0, 'No captured previews')
        time.sleep(.5)
        subprocess.run(['grim', '-o', screen, str(artifacts / 'all-windows.png')], check=True)
        assert all(w['capture'] for w in opened['windows']), opened
        checks.append('Real windows across workspaces have capture handles and live previews')
        assert opened['windows'], 'A real user window is required'
        chosen = next((w for w in opened['windows'] if w['workspace'] != original.get('workspace', {}).get('id')), opened['windows'][0])
        app = chosen['app']
        ipc('search', app.upper())
        filtered = wait(lambda s: s['windows'] and all(app.lower() in (w['app'] + ' ' + w['title']).lower() for w in s['windows']), 'App search did not filter')
        checks.append('Case-insensitive application search filters the actual windows')
        ipc('search', 'no-such-window-frost-overview-987654321')
        wait(lambda s: len(s['windows']) == 0, 'Empty search results not reflected')
        ipc('search', '')
        ipc('workspace', chosen['workspace'])
        wait(lambda s: s['windows'] and all(w['workspace'] == chosen['workspace'] for w in s['windows']), 'Workspace filter failed')
        subprocess.run(['grim', '-o', screen, str(artifacts / 'workspace-filter.png')], check=True)
        checks.append('Empty search and workspace filtering update without stale entries')
        ipc('workspace', 0)
        current = wait(lambda s: len(s['windows']) == len(opened['windows']), 'All windows did not return')
        if len(current['windows']) > 1:
            selected = current['selected']
            key('Tab')
            wait(lambda s: s['selected'] != selected, 'Tab did not select the next window')
        key('Escape')
        wait(lambda s: not s['open'] and s['views'] == 0 and s['previews'] == 0, 'Capture resources survived closing')
        assert active().get('address') == original.get('address'), 'Cancel changed the focused window'
        checks.append('Keyboard selection and Escape work; cancel preserves focus and releases all captures')
        ipc('open', screen)
        wait(lambda s: s['views'] == 1, 'Overview did not reopen')
        ipc('search', app)
        ipc('workspace', chosen['workspace'])
        current = wait(lambda s: s['windows'] and all(w['workspace'] == chosen['workspace'] for w in s['windows']), 'Activation target not ready')
        expected = current['selected']
        key('Return')
        wait(lambda s: not s['open'] and s['views'] == 0, 'Activation did not close the overview')
        end = time.monotonic() + 5
        while active().get('address') != expected and time.monotonic() < end: time.sleep(.1)
        assert active().get('address') == expected, (active(), expected)
        checks.append('Enter activates the selected real window, including another workspace')
        restore(original.get('address'))
        for _ in range(6):
            ipc('open', screen)
            time.sleep(.04)
            ipc('hide')
            time.sleep(.04)
        final = wait(lambda s: not s['open'] and not s['loaded'] and s['views'] == 0 and s['previews'] == 0, 'Interrupted animations leaked a view or capture')
        checks.append('Six interrupted open/close cycles leave no view or capture alive')
        binds = json.loads(subprocess.check_output(['hyprctl', 'binds', '-j'], text=True))
        # Lua dispatchers expose an opaque callback id rather than the command text.
        assert any(b.get('key') == 'Tab' and b.get('modmask', 0) & 64 for b in binds), 'Super+Tab is not registered'
        assert not subprocess.check_output(['hyprctl', 'configerrors'], text=True).strip()
        checks.append('Hyprland overview binding is registered without config errors')
        report = {'passed': True, 'checks': checks, 'initial_previews': opened['previews'], 'window_count': len(opened['windows']), 'final': final}
        (artifacts / 'overview-smoke.json').write_text(json.dumps(report, ensure_ascii=False, indent=2))
        print(json.dumps(report, ensure_ascii=False))
    finally:
        ipc('hide')
        time.sleep(.35)
        restore(original.get('address'))
        if initial['open']: ipc('open', initial['screen'])


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--artifacts', type=Path, required=True)
    main(parser.parse_args().artifacts)
