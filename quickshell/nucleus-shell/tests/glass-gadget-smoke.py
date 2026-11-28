#!/usr/bin/env python3
"""Exercise the real handset with a Wayland pointer and an isolated MPRIS player."""
import argparse
import json
from pathlib import Path
import subprocess
import time


def main(folder, pointer):
    folder.mkdir(parents=True, exist_ok=True)
    shell = Path.home() / '.config/quickshell/nucleus-shell'
    prefix = ['qs', '-p', str(shell), 'ipc', 'call']
    def ipc(target, method, *args):
        return subprocess.check_output(prefix + [target, method] + list(args), text=True, timeout=8).strip()
    def state(): return json.loads(ipc('glassGadget', 'status'))
    def view(): return json.loads(ipc('glassHandset', 'status'))
    def wait(test, message):
        end = time.monotonic() + 8
        while time.monotonic() < end:
            if test(): return
            time.sleep(.08)
        raise AssertionError(message)
    def dispatch(code):
        assert subprocess.check_output(['hyprctl', 'dispatch', code], text=True).strip() == 'ok'
    def escape():
        for direction in ['down', 'up']:
            dispatch('hl.dsp.send_key_state({mods="",key="Escape",state="' + direction + '"})')
    monitor = next(m for m in json.loads(subprocess.check_output(['hyprctl', 'monitors', '-j'], text=True)) if m['focused'])
    cursor = json.loads(subprocess.check_output(['hyprctl', 'cursorpos', '-j'], text=True))
    initial = state()
    original_window = json.loads(subprocess.check_output(['hyprctl', 'activewindow', '-j'], text=True))
    process = subprocess.Popen([str(pointer), str(monitor['width']), str(monitor['height'])], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
    player = None
    checks = []
    def event(command, x=0, y=0):
        process.stdin.write(f'{command} {round(x)} {round(y)}\n'); process.stdin.flush()
        assert process.stdout.readline().strip() == 'ok'
    def click(x, y):
        event('m', x, y); event('d'); event('u')
    def button(name):
        candidates = [b for b in view()['buttons'] if b['name'] == name and b['enabled']]
        assert candidates, (name, view())
        chosen = max(candidates, key=lambda b: b['y'])
        click(chosen['x'], chosen['y'])
    def shot(name): subprocess.run(['grim', '-o', monitor['name'], str(folder / name)], check=True)
    def ready(): return view()['reveal'] == 1 and view()['extension'] == 1
    try:
        ipc('glassGadget', 'hide')
        ipc('glassGadget', 'open', 'controls')
        wait(ready, 'Handset did not open')
        time.sleep(.15)
        portrait = view()
        r = portrait['rect']
        assert 0 <= r['x'] and 0 <= r['y'] and r['y'] + r['height'] <= monitor['height']
        layers = json.loads(subprocess.check_output(['hyprctl', 'layers', '-j'], text=True))
        namespaces = [layer['namespace'] for mon in layers.values() for level in mon['levels'].values() for layer in level]
        assert 'nucleus:glassGadget' in namespaces and 'nucleus:sidebarRight' not in namespaces
        checks.append('One portrait handset is on screen; no obsolete right sidebar is mapped')
        shot('handset-verified.png')
        button('gadget-settings')
        wait(lambda: view()['turn'] == 1, 'Settings did not rotate into landscape')
        landscape = view()
        assert landscape['rect']['width'] > portrait['rect']['width'] * 2
        assert state()['landscape'] and landscape['loaded']
        checks.append('A real pointer click rotates the same handset into landscape settings')
        shot('settings-verified.png')
        button('gadget-arrow_back')
        wait(lambda: view()['turn'] == 0, 'Back did not return to portrait')
        checks.append('The back button returns to the portrait controls')
        bar = json.loads(ipc('glassShell', 'status'))
        click(monitor['width'] - bar['rightWidth'] + 13, 34)
        wait(lambda: not view()['loaded'] and view()['reveal'] == 0, 'Original bar area did not dismiss the handset')
        checks.append('Clicking the original right bar area closes the handset and unloads its contents')
        ipc('glassGadget', 'open', 'controls')
        wait(ready, 'Handset did not reopen')
        escape()
        wait(lambda: not view()['loaded'], 'Escape did not release contents')
        checks.append('Escape closes the handset through the compositor keyboard path')
        for _ in range(5):
            ipc('glassGadget', 'open', 'settings'); time.sleep(.04)
            ipc('glassGadget', 'open', 'controls'); time.sleep(.04)
            ipc('glassGadget', 'hide')
        wait(lambda: view()['reveal'] == 0 and view()['turn'] == 0 and not view()['loaded'], 'Interrupted rotations did not settle')
        checks.append('Interrupted openings and rotations settle with no content loader left active')
        subprocess.run(['notify-send', '--app-name=Frost Gadget Test', '--expire-time=2400', 'ガラス端末の通知', 'タップすると通知履歴を開きます'], check=True)
        wait(lambda: view()['peeking'] and view()['reveal'] == 1, 'Notification did not raise the handset')
        assert not view()['loaded'], view()
        shot('notification-peek-verified.png')
        r = view()['rect']; click(r['x'] + 150, r['y'] + 50)
        wait(lambda: state()['opened'] and state()['page'] == 'notifications' and ready(), 'Tapping the notification did not open history')
        checks.append('A real notification peeks from the bottom without loading controls; tapping opens history')
        shot('notifications-verified.png')
        ipc('glassGadget', 'hide')
        time.sleep(.4)
        subprocess.run(['notify-send', '--app-name=Frost Gadget Test', '--expire-time=1400', '自動収納の確認', '期限後に閉じます'], check=True)
        wait(lambda: state()['peeking'], 'Second notification did not arrive')
        wait(lambda: not state()['peeking'] and view()['reveal'] == 0, 'Notification did not retract after expiry')
        checks.append('An expired notification retracts automatically')
        fixture = Path(__file__).with_name('glass-shell-smoke.py')
        player = subprocess.Popen(['python', str(fixture), '--fixture', str(folder)], stdout=subprocess.DEVNULL, stderr=(folder / 'fixture.log').open('w'))
        wait(lambda: (folder / 'fixture-ready').exists(), 'Isolated media fixture did not start')
        ipc('glassGadget', 'open', 'controls')
        wait(ready, 'Handset did not open for playback')
        for _ in range(10):
            if view()['player'] == 'Frost Test Player': break
            button('gadget-swap_horiz')
            time.sleep(.1)
        assert view()['player'] == 'Frost Test Player', 'Do not send playback commands to a real player'
        wait(lambda: any(b['name'] == 'gadget-pause' and b['enabled'] for b in view()['buttons']), 'Media controls did not bind')
        button('gadget-pause')
        calls = folder / 'mpris-calls.jsonl'
        wait(lambda: calls.exists() and 'Pause' in calls.read_text(), 'Playback button did not reach MPRIS')
        checks.append('A real playback-button click reaches the isolated MPRIS player')
        button('gadget-close')
        wait(lambda: not view()['loaded'], 'Close button did not unload')
        checks.append('The close button releases the handset content')
        plugin = json.loads(subprocess.check_output(['hyprctl', 'hyprglass', 'status', '-j'], text=True))
        assert plugin['versionCheck'] == 'match' and plugin['shaders'] == 'ready'
        assert plugin['features']['layers']['active'] and not plugin['features']['windows']['enabled']
        assert not subprocess.check_output(['hyprctl', 'configerrors'], text=True).strip()
        checks.append('Refractive shell rendering is active with matching 0.57 ABI and no config errors')
        report = {'passed': True, 'checks': checks, 'portrait': portrait, 'landscape': landscape, 'hyprglass': plugin}
        (folder / 'glass-gadget-smoke.json').write_text(json.dumps(report, ensure_ascii=False, indent=2))
        print(json.dumps({'passed': True, 'checks': checks}, ensure_ascii=False))
    finally:
        if player:
            player.terminate(); player.wait(timeout=5)
        ipc('glassGadget', 'hide')
        event('u'); process.stdin.close(); process.wait(timeout=5)
        if original_window.get('address'):
            dispatch('hl.dsp.focus({window="address:' + original_window['address'] + '"})')
        dispatch(f'hl.dsp.cursor.move({{x={cursor["x"]},y={cursor["y"]}}})')
        if initial['opened']: ipc('glassGadget', 'open', 'settings' if initial['landscape'] else initial['page'])


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--artifacts', type=Path, required=True)
    parser.add_argument('--pointer', type=Path, required=True)
    args = parser.parse_args()
    main(args.artifacts, args.pointer)
