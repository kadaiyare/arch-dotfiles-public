#!/usr/bin/env python3
"""Verify the native studio, including read-only browsing and persisted material controls."""
import argparse
import json
from pathlib import Path
import subprocess
import time


def main(folder, pointer):
    folder.mkdir(parents=True, exist_ok=True)
    home = Path.home()
    prefix = ['qs', '-p', str(home / '.config/quickshell/nucleus-shell'), 'ipc', 'call']
    def ipc(target, method, *args):
        deadline = time.monotonic() + 8
        while True:
            output = subprocess.check_output(prefix + [target, method] + list(args), text=True, timeout=8).strip()
            if output not in ['Not ready to accept queries yet.', 'Target not found.']: return output
            if time.monotonic() >= deadline: raise RuntimeError(output)
            time.sleep(.1)
    def view(): return json.loads(ipc('glassHandset', 'status'))
    def studio(): return json.loads(ipc('settingsStudio', 'status'))
    def wait(test, message):
        end = time.monotonic() + 8
        while time.monotonic() < end:
            if test(): return
            time.sleep(.08)
        raise AssertionError(message)
    def dispatch(code): assert subprocess.check_output(['hyprctl', 'dispatch', code], text=True).strip() == 'ok'
    def key(name):
        for direction in ['down', 'up']: dispatch('hl.dsp.send_key_state({mods="",key="' + name + '",state="' + direction + '"})')
    monitor = next(m for m in json.loads(subprocess.check_output(['hyprctl', 'monitors', '-j'], text=True)) if m['focused'])
    cursor = json.loads(subprocess.check_output(['hyprctl', 'cursorpos', '-j'], text=True))
    original_window = json.loads(subprocess.check_output(['hyprctl', 'activewindow', '-j'], text=True))
    config_path = home / '.config/nucleus-shell/config/configuration.json'
    preference_path = home / '.config/nucleus-shell/config/glass-gadget.json'
    preferences = preference_path.read_text()
    config = json.loads(config_path.read_text())
    output = subprocess.check_output(['wpctl', 'get-volume', '@DEFAULT_AUDIO_SINK@'], text=True)
    source = subprocess.check_output(['wpctl', 'get-volume', '@DEFAULT_AUDIO_SOURCE@'], text=True)
    process = subprocess.Popen([str(pointer), str(monitor['width']), str(monitor['height'])], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
    def event(command, x=0, y=0):
        process.stdin.write(f'{command} {round(x)} {round(y)}\n'); process.stdin.flush(); assert process.stdout.readline().strip() == 'ok'
    def click(x, y): event('m', x, y); event('d'); event('u')
    def control(name): return next(c for c in studio()['controls'] if c['name'] == name)
    def shot(name): subprocess.run(['grim', '-o', monitor['name'], str(folder / name)], check=True)
    checks = []
    try:
        ipc('glassGadget', 'open', 'controls')
        wait(lambda: view()['reveal'] == 1 and view()['extension'] == 1, 'Handset did not settle')
        portrait = view()['rect']
        assert abs(portrait['x'] + portrait['width'] + 24 - monitor['width']) < 1, portrait
        shot('right-handset-verified.png')
        ipc('glassGadget', 'open', 'settings')
        wait(lambda: view()['turn'] == 1, 'Studio did not settle')
        landscape = view()['rect']
        assert abs(landscape['x'] + landscape['width'] / 2 - monitor['width'] / 2) < 1, landscape
        assert abs(landscape['y'] + landscape['height'] / 2 - monitor['height'] / 2) < 1, landscape
        checks.append('The normal handset is on the right and the expanded studio is centered on both axes')
        for name, page in [('Home', 13), ('Glass', 14), ('Appearance', 3), ('Space', 16), ('Audio', 2), ('Connections', 17), ('Notifications', 8), ('Behavior', 18)]:
            ipc('settingsStudio', 'select', name)
            wait(lambda: studio()['page'] == page and studio()['loaded'], name + ' failed to load')
            if name == 'Audio': assert view()['mixerViews'] == 1
            if name in ['Home', 'Glass', 'Appearance', 'Audio']: shot(name.lower() + '-verified.png')
        assert json.loads(config_path.read_text()) == config, 'Browsing pages changed saved preferences'
        assert subprocess.check_output(['wpctl', 'get-volume', '@DEFAULT_AUDIO_SINK@'], text=True) == output
        assert subprocess.check_output(['wpctl', 'get-volume', '@DEFAULT_AUDIO_SOURCE@'], text=True) == source
        checks.append('All eight studio sections load; browsing changes neither settings nor volume or mute state')
        ipc('settingsStudio', 'filter', 'マイク')
        assert studio()['results'] == [2], studio()
        search = control('studio-search'); click(search['x'], search['y']); key('Return')
        wait(lambda: studio()['page'] == 2 and studio()['search'] == '', 'Search did not select the sound page')
        checks.append('Japanese search and a real Return key select the matching section')
        ipc('settingsStudio', 'select', 'Glass'); wait(lambda: studio()['page'] == 14, 'Material page failed')
        slider = control('studio-refraction')
        click(slider['x'] + slider['width'] * .12, slider['y'])
        wait(lambda: abs(json.loads(preference_path.read_text())['refraction'] - json.loads(preferences)['refraction']) > .03, 'Material slider did not persist')
        toggle = control('studio-glass-enabled'); click(toggle['x'], toggle['y'])
        def material_enabled(): return json.loads(subprocess.check_output(['hyprctl', 'hyprglass', 'status', '-j'], text=True))['features']['layers']['enabled']
        wait(lambda: not material_enabled(), 'The material switch did not reach the compositor')
        click(toggle['x'], toggle['y'])
        wait(material_enabled, 'The material switch did not restore glass')
        checks.append('Real material-control input persists values and toggles compositor refraction')
        preference_path.write_text(preferences)
        time.sleep(.4)
        ipc('glassGadget', 'hide')
        wait(lambda: not view()['loaded'] and view()['mixerViews'] == 0, 'Resources were not released')
        ipc('glassGadget', 'open', 'settings'); wait(lambda: view()['turn'] == 1, 'Studio did not reopen')
        assert json.loads(preference_path.read_text()) == json.loads(preferences)
        checks.append('Preferences survive reopening and sound-stream tracking is released on close')
        ipc('settingsStudio', 'select', 'Home'); shot('studio-final.png')
        assert not subprocess.check_output(['hyprctl', 'configerrors'], text=True).strip()
        report = {'passed': True, 'checks': checks, 'portrait': portrait, 'landscape': landscape}
        (folder / 'settings-studio-smoke.json').write_text(json.dumps(report, ensure_ascii=False, indent=2))
        print(json.dumps(report, ensure_ascii=False))
    finally:
        preference_path.write_text(preferences)
        ipc('glassGadget', 'hide')
        event('u'); process.stdin.close(); process.wait(timeout=5)
        if original_window.get('address'): dispatch('hl.dsp.focus({window="address:' + original_window['address'] + '"})')
        dispatch(f'hl.dsp.cursor.move({{x={cursor["x"]},y={cursor["y"]}}})')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--artifacts', type=Path, required=True)
    parser.add_argument('--pointer', type=Path, required=True)
    args = parser.parse_args()
    main(args.artifacts, args.pointer)
