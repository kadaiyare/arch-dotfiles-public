#!/usr/bin/env python3
"""Test native pointer drag/drop with two temporary windows on empty workspaces."""
import argparse
import json
import os
from pathlib import Path
import subprocess
import time


def main(artifacts, pointer, shortcut):
    artifacts.mkdir(parents=True, exist_ok=True)
    prefix = ['qs', '-p', str(Path.home() / '.config/quickshell/nucleus-shell'), 'ipc', 'call']
    def ipc(target, method, *args):
        return subprocess.check_output(prefix + [target, method] + [str(a) for a in args], text=True, timeout=8).strip()
    def state(): return json.loads(ipc('overview', 'status'))
    def view(): return json.loads(ipc('overviewView', 'status'))
    def clients(): return json.loads(subprocess.check_output(['hyprctl', 'clients', '-j'], text=True))
    def dispatch(code):
        result = subprocess.check_output(['hyprctl', 'dispatch', code], text=True)
        assert result.strip() == 'ok', result
    def wait(test, message):
        end = time.monotonic() + 8
        while time.monotonic() < end:
            if test(): return
            time.sleep(.1)
        raise AssertionError(message)
    original = json.loads(subprocess.check_output(['hyprctl', 'activewindow', '-j'], text=True))
    cursor = json.loads(subprocess.check_output(['hyprctl', 'cursorpos', '-j'], text=True))
    monitor = next(m for m in json.loads(subprocess.check_output(['hyprctl', 'monitors', '-j'], text=True)) if m['focused'])
    classes = ['frost-overview-test-a-' + str(os.getpid()), 'frost-overview-test-b-' + str(os.getpid())]
    occupied = {w['workspace']['id'] for w in clients()}
    first, second = [i for i in range(1, 21) if i not in occupied][:2]
    process = None
    checks = []
    def restore_focus():
        if original.get('address'): dispatch('hl.dsp.focus({window="address:' + original['address'] + '"})')
    try:
        ipc('overview', 'hide')
        time.sleep(.35)
        for app, workspace in zip(classes, [first, second]):
            command = 'foot --app-id=' + app + ' --title="Frost Workspace Test" /usr/bin/sleep 90'
            dispatch('hl.dsp.exec_cmd(' + json.dumps(command) + ',{workspace="' + str(workspace) + ' silent"})')
            wait(lambda: any(w['class'] == app for w in clients()), 'Temporary test window did not open')
            window = next(w for w in clients() if w['class'] == app)
            if window['workspace']['id'] != workspace:
                dispatch('hl.dsp.window.move({window="address:' + window['address'] + '",workspace=' + str(workspace) + ',follow=false})')
        restore_focus()
        addresses = [next(w['address'] for w in clients() if w['class'] == app) for app in classes]
        ipc('overview', 'open', monitor['name'])
        wait(lambda: state()['views'] == 1 and state()['previews'] >= len(addresses), 'Overview did not load')
        time.sleep(.5)
        data = view()
        assert data['mode'] == 'workspaces' and {first, second} <= {c['workspace'] for c in data['workspaces']}
        assert all(any(w['address'] == address for card in data['workspaces'] for w in card['windows']) for address in addresses)
        checks.append('All mode shows complete workspaces including their actual window layout')
        assert all(c['x'] >= 0 and c['y'] >= 0 and c['y'] + c['height'] <= monitor['height'] / monitor['scale'] - 110 for c in data['workspaces']), data
        assert all(w['opaque'] for c in data['workspaces'] for w in c['windows']), data
        checks.append('Workspace cards fit on screen and all preview mattes are opaque')
        width = round(monitor['width'] / monitor['scale']); height = round(monitor['height'] / monitor['scale'])
        process = subprocess.Popen([str(pointer), str(width), str(height)], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
        def event(command, x=0, y=0):
            process.stdin.write(f'{command} {round(x)} {round(y)}\n'); process.stdin.flush()
            assert process.stdout.readline().strip() == 'ok'
        def window_geometry(address):
            return next(w for card in view()['workspaces'] for w in card['windows'] if w['address'] == address)
        def target_header(workspace):
            card = next(c for c in view()['workspaces'] if c['workspace'] == workspace)
            return card['x'] + card['width'] / 2, card['y'] + 15
        def center(rect): return rect['x'] + rect['width'] / 2, rect['y'] + rect['height'] / 2
        def drag(address, destination, expect_workspace, expect_window=''):
            x, y = center(window_geometry(address)); tx, ty = destination
            event('m', x, y); event('d')
            for step in range(1, 19): event('m', x + (tx - x) * step / 18, y + (ty - y) * step / 18)
            time.sleep(.12)
            current = view()
            assert current['dragging'] == address, current
            assert current['dropWorkspace'] == expect_workspace and current['dropWindow'] == expect_window, current
            event('u')
            time.sleep(.5)
        def workspace(address): return next(w['workspace']['id'] for w in clients() if w['address'] == address)
        drag(addresses[0], target_header(second), second)
        wait(lambda: workspace(addresses[0]) == second, 'Moving by pointer did not reach Hyprland')
        checks.append('Dropping onto a workspace header moves the real window without leaving the overview')
        drag(addresses[0], target_header(first), first)
        wait(lambda: workspace(addresses[0]) == first, 'Moving back failed')
        drag(addresses[0], center(window_geometry(addresses[1])), second, addresses[1])
        wait(lambda: workspace(addresses[0]) == second and workspace(addresses[1]) == first, 'Swap did not exchange both workspaces')
        checks.append('Dropping onto another window exchanges both real windows between workspaces')
        drag(addresses[0], center(window_geometry(addresses[1])), first, addresses[1])
        wait(lambda: workspace(addresses[0]) == first and workspace(addresses[1]) == second, 'Swap back failed')
        drag(addresses[0], (40, 400), 0)
        assert workspace(addresses[0]) == first
        checks.append('Dropping outside a workspace cancels the move')
        subprocess.run(['grim', '-o', monitor['name'], str(artifacts / 'workspace-drag-verified.png')], check=True)
        ipc('overview', 'hide')
        wait(lambda: state()['views'] == 0 and state()['previews'] == 0, 'Capture resources were not released')
        # Verify actual compositor hotkeys, rather than injecting keys directly into the Qt window.
        if shortcut:
            subprocess.run([str(shortcut)], check=True)
            wait(lambda: state()['open'] and state()['views'] == 1, 'Super+Tab did not open the overview')
            subprocess.run([str(shortcut)], check=True)
            wait(lambda: not state()['open'] and state()['views'] == 0, 'Super+Tab did not close the overview')
            checks.append('Real Super+Tab input opens and closes the overview, releasing captures')
        (artifacts / 'workspace-smoke.json').write_text(json.dumps({'passed': True, 'checks': checks}, ensure_ascii=False, indent=2))
        print(json.dumps({'passed': True, 'checks': checks}, ensure_ascii=False))
    finally:
        ipc('overview', 'hide')
        if process:
            try:
                process.stdin.write('u 0 0\n'); process.stdin.flush(); process.stdout.readline()
            finally:
                process.stdin.close(); process.wait(timeout=5)
        for window in clients():
            if window['class'] in classes: dispatch('hl.dsp.window.close({window="address:' + window['address'] + '"})')
        time.sleep(.35)
        restore_focus()
        dispatch(f'hl.dsp.cursor.move({{x={cursor["x"]},y={cursor["y"]}}})')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--artifacts', type=Path, required=True)
    parser.add_argument('--pointer', type=Path, required=True)
    parser.add_argument('--shortcut', type=Path)
    args = parser.parse_args()
    main(args.artifacts, args.pointer, args.shortcut)
